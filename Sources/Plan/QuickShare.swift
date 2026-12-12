import AppKit
import Foundation
import Network

/// Android'deki Hızlı Paylaş ile aynı protokol:
///  - mDNS: `_qshare._tcp`, servis adı "QS"+kimlik[0..10], TXT: n=cihaz adı, i=kimlik  (Swift: NetService/NWBrowser)
///  - Alma, gönderme ve Link eşitleme: düz TCP, `POST /u` + `X-Name` + `Content-Length` …  (Rust: rust/plan_core/src/share)
/// Telefon/TV, aynı ağdaki açık Mac'i bulur ve dosyayı doğrudan gönderir.
struct QSDevice: Identifiable, Hashable {
    let id: String          // Bonjour servis adı
    let name: String        // TXT "n" (cihaz adı)
    let endpoint: NWEndpoint
}

/// Paylaşım ekranındaki bilgi satırı (bildirim yok; yalnızca panelde gösterilir).
struct QSInfo: Equatable {
    enum Kind { case sending, sent, receiving, received, failed }
    var kind: Kind
    var text: String
    var folder: URL? = nil      // alınan dosyanın kaydedildiği klasör (satıra tıklayınca açılır)
    var icon: String {
        switch kind {
        case .sending: return "arrow.up.circle"
        case .sent: return "checkmark.circle"
        case .receiving: return "arrow.down.circle"
        case .received: return "arrow.down.circle.fill"
        case .failed: return "exclamationmark.triangle"
        }
    }
}

extension Notification.Name { static let notesChangedBySync = Notification.Name("notesChangedBySync") }

final class QuickShare: ObservableObject {
    static let shared = QuickShare()
    @Published var running = false
    @Published var message = ""
    @Published var info: QSInfo?        // son gönderme / alma durumu (paylaşım ekranında tek satır)
    @Published var devices: [QSDevice] = []
    @Published var sendingTo = Set<String>()
    @Published var syncing = false
    /// Cihaz satırındaki klasör simgesinin kısa süreli rengi: true = yeşil (olumlu), false = kırmızı (olumsuz). Bildirim yerine bu gösterilir.
    @Published var folderState: [String: Bool] = [:]
    /// Eşitleme (elle ve otomatik) sonucu: "ON" yazısının kısa süreli rengi. true = yeşil, false = kırmızı, nil = normal.
    @Published var syncState: Bool?
    private var syncReset: DispatchWorkItem?
    @Published var startFailed = false          // paylaşım açılamadı: kısa süre kırmızı (anten simgesi)
    private var folderResets: [String: DispatchWorkItem] = [:]

    // Pano → telefon: paylaşım açık olduğu sürece Mac'te kopyalanan her metin/bağlantı bulunan Android cihazların panosuna da kopyalanır.
    private var clipText: String?                   // en son gönderilecek pano metni
    private var clipTried = Set<String>()           // bu metnin denendiği cihazlar (her metin her cihaza bir kez)
    private var clipChange = 0                      // son görülen NSPasteboard.changeCount
    private var clipInitial = false                 // düğmeyle açılışta o an panodaki metin de gönderilir
    private var clipTimer: Timer?
    private let clipQueue = DispatchQueue(label: "qs.clip", qos: .utility)

    // Otomatik eşitleme KURALI: Hızlı Paylaş açık olduğu sürece cihaz taraması sürer; taramada görünen her cihazla
    // (açılışta bulunanlar ve sonradan açılanlar) kısa bir bekleyişten sonra bir kez eşitlenir. Cihaz kaybolup yeniden
    // görünürse yeniden eşitlenir. Eşitleme yalnızca yeni/değişen dosyaları gönderir/alır; fark yoksa sessiz kalır.
    private var autoSynced = Set<String>()      // bu görünüşte eşitlenmiş cihaz kimlikleri
    private var autoPending = false

    private var server: RustShare.Server?
    private var service: NetService?
    private var browser: NWBrowser?

    /// Bir kez hesaplanır (Bonjour sonuçlarında her cihaz için UserDefaults'a gidilmesin).
    static let identity: String = {
        if let i = UserDefaults.standard.string(forKey: "qsId") { return i }
        let i = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        UserDefaults.standard.set(i, forKey: "qsId"); return i
    }()

    static var receiveDir: URL {
        let d = UserDefaults.standard.string(forKey: "recvDir").map { URL(fileURLWithPath: $0, isDirectory: true) }
            ?? FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    // MARK: Aç / kapat

    func start() {
        guard server == nil else { return }
        RustShare.setLanguage()
        // Alma sunucusu Rust'ta; Bonjour yalnızca onun portunu duyurur.
        guard let s = RustShare.Server(recvDir: Self.receiveDir, linkRoot: NotesStore.root,
                                       onEvent: { [weak self] e in self?.handle(e) }) else {
            DispatchQueue.main.async {
                self.message = L("Paylaşım açılamadı", "Could not start sharing")
                self.startFailed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) { self.startFailed = false }
            }
            return
        }
        server = s
        UserDefaults.standard.set(true, forKey: "qsOn")
        let id = Self.identity
        let name = Self.deviceName
        let port = Int32(s.port)
        DispatchQueue.main.async {
            self.running = true
            let svc = NetService(domain: "local.", type: "_qshare._tcp.", name: "QS" + String(id.prefix(10)), port: port)
            svc.setTXTRecord(NetService.data(fromTXTRecord: ["n": Data(name.utf8), "i": Data(id.utf8)]))
            svc.publish()
            self.service = svc
        }
        startBrowsing()
        DispatchQueue.main.async { self.startClipWatch() }
    }

    /// Cihaz listesi her güncellendiğinde çağrılır: henüz eşitlenmemiş cihaz varsa 2 sn sonra (diğerleri de çıksın diye) eşitler.
    private func autoSyncIfNeeded() {
        autoSynced.formIntersection(devices.map { $0.id })          // kaybolan cihaz bir sonraki görünüşte yeniden eşitlenir
        guard !autoPending, devices.contains(where: { !autoSynced.contains($0.id) }) else { return }
        autoPending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.runAutoSync() }
    }

    private func runAutoSync() {
        guard running else { autoPending = false; return }
        if syncing { DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.runAutoSync() }; return }
        autoPending = false
        let fresh = devices.filter { !autoSynced.contains($0.id) }
        guard !fresh.isEmpty else { return }
        fresh.forEach { autoSynced.insert($0.id) }
        sync(with: fresh, auto: true)
    }

    func stop() {
        server?.stop(); server = nil
        UserDefaults.standard.set(false, forKey: "qsOn")
        browser?.cancel(); browser = nil
        Self.clearAddresses()
        DispatchQueue.main.async { self.stopClipWatch() }
        DispatchQueue.main.async {
            self.service?.stop(); self.service = nil
            self.running = false
            self.devices = []
            self.autoSynced = []; self.autoPending = false
            self.info = nil
        }
    }

    /// Paylaş düğmesi: açılırken panodaki metin/bağlantı da, sonra kopyalananlar da cihazlara gönderilir.
    func toggle() {
        if running { stop(); return }
        clipInitial = true
        start()
    }

    /// Açık kaldığı sürece panoyu izler (0,5 sn'de bir değişim sayacına bakar).
    private func startClipWatch() {
        guard clipTimer == nil else { return }
        clipTried = []
        clipText = nil
        clipChange = clipInitial ? -1 : NSPasteboard.general.changeCount
        clipInitial = false
        clipTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.pollClipboard() }
        clipTimer?.tolerance = 0.4          // sistem uyanmaları birleştirebilsin (pil / boşta CPU tasarrufu)
    }

    private func stopClipWatch() {
        clipTimer?.invalidate(); clipTimer = nil
        clipText = nil; clipTried = []
    }

    private func pollClipboard() {
        let pb = NSPasteboard.general
        guard pb.changeCount != clipChange else { return }
        clipChange = pb.changeCount
        // Finder'dan kopyalanan dosyalar ve boş/çok büyük metin gönderilmez
        if pb.types?.contains(.fileURL) == true { return }
        var t = pb.string(forType: .string)
        if t == nil, let u = NSURL(from: pb) { t = u.absoluteString }
        guard let text = t?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty,
              text.utf8.count <= (1 << 20), text != clipText else { return }
        clipText = text
        clipTried = []
        sendClipboard(to: devices)
    }

    /// Metni henüz denenmemiş cihazlara bir kez gönderir (arka planda, sessiz).
    /// Cihaz listesi her güncellenince de çağrılır: sonradan bulunan cihaz da en son metni alır.
    private func sendClipboard(to list: [QSDevice]) {
        guard let text = clipText else { return }
        let fresh = list.filter { !clipTried.contains($0.id) }
        guard !fresh.isEmpty else { return }
        fresh.forEach { clipTried.insert($0.id) }
        clipQueue.async { [self] in
            for d in fresh {
                guard let addr = Self.address(for: d) else { continue }
                if !RustShare.sendClip(text, toAddress: addr) { Self.forgetAddress(d) }   // sessiz: alttaki bilgi satırına yazılmaz
            }
        }
    }

    /// Paylaşım ekranı açılınca: kapalıysa kendiliğinden açar (elle "Aç"a basmaya gerek kalmaz).
    func ensureRunning() { if !running { start() } }

    /// Açık cihaz aramasını yeniden başlatır (paylaşım ekranındaki ⟳ simgesi).
    func refreshDevices() {
        if server == nil { start() } else { startBrowsing() }
    }

    // MARK: Açık cihazları bul (aynı ağda _qshare._tcp yayınlayanlar)
    private func startBrowsing() {
        browser?.cancel()
        let b = NWBrowser(for: .bonjourWithTXTRecord(type: "_qshare._tcp", domain: nil), using: .tcp)
        let myName = "QS" + String(Self.identity.prefix(10))
        b.browseResultsChangedHandler = { [weak self] results, _ in
            var out: [QSDevice] = []
            for r in results {
                guard case let .service(name, _, _, _) = r.endpoint else { continue }
                var title = name, id = ""
                if case let .bonjour(txt) = r.metadata {
                    title = txt.dictionary["n"] ?? name
                    id = txt.dictionary["i"] ?? ""
                }
                if name == myName || id == Self.identity { continue }   // kendimizi listeleme
                out.append(QSDevice(id: name, name: title, endpoint: r.endpoint))
            }
            out.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            DispatchQueue.main.async {
                self?.devices = out
                self?.sendClipboard(to: out)
                self?.autoSyncIfNeeded()
            }
        }
        b.start(queue: .global(qos: .utility))
        browser = b
    }

    // Çözülen "ip:port" adresleri kısa süre saklanır: her pano metni / gönderim için yeni bir TCP bağlantısı
    // açılıp kapatılmasın. Gönderim başarısız olursa kayıt silinir ve bir sonraki denemede yeniden çözülür.
    private static let addrLock = NSLock()
    private static var addrCache: [String: (addr: String, at: Date)] = [:]

    static func address(for d: QSDevice) -> String? {
        addrLock.lock()
        if let c = addrCache[d.id], Date().timeIntervalSince(c.at) < 60 { addrLock.unlock(); return c.addr }
        addrLock.unlock()
        guard let a = resolveAddress(d.endpoint) else { return nil }
        addrLock.lock(); addrCache[d.id] = (a, Date()); addrLock.unlock()
        return a
    }

    static func forgetAddress(_ d: QSDevice) {
        addrLock.lock(); addrCache[d.id] = nil; addrLock.unlock()
    }

    static func clearAddresses() {
        addrLock.lock(); addrCache.removeAll(); addrLock.unlock()
    }

    /// Bonjour uç noktasını Rust'ın kullanacağı "ip:port" adresine çevirir (IPv4 tercih edilir). Engelleyici (≤ 8 sn).
    static func resolveAddress(_ ep: NWEndpoint) -> String? {
        let params = NWParameters.tcp
        if let ip = params.defaultProtocolStack.internetProtocol as? NWProtocolIP.Options { ip.version = .v4 }
        let conn = NWConnection(to: ep, using: params)
        let sem = DispatchSemaphore(value: 0)
        var addr: String?
        conn.stateUpdateHandler = { st in
            switch st {
            case .ready:
                if case let .hostPort(host, port)? = conn.currentPath?.remoteEndpoint {
                    var h = "\(host)"
                    if let i = h.firstIndex(of: "%") { h = String(h[..<i]) }     // arayüz eki (fe80::1%en0)
                    addr = h.contains(":") ? "[\(h)]:\(port.rawValue)" : "\(h):\(port.rawValue)"
                }
                sem.signal()
            case .failed, .cancelled: sem.signal()
            default: break
            }
        }
        conn.start(queue: DispatchQueue(label: "qs.resolve"))
        _ = sem.wait(timeout: .now() + 8)
        conn.cancel()
        return addr
    }

    // MARK: Dosya gönder (Rust: client::send_files)
    /// `toLink` true: karşı cihazın Link klasörüne, false: indirme (Download) klasörüne.
    func send(_ files: [URL], to d: QSDevice, toLink: Bool = false) {
        guard !files.isEmpty else { return }
        let first = files[0].lastPathComponent
        DispatchQueue.main.async {
            self.sendingTo.insert(d.id)
            let sendingText = files.count == 1 ? L("Gönderiliyor: \(first)", "Sending: \(first)") : L("Gönderiliyor: \(files.count) dosya → \(d.name)", "Sending \(files.count) files → \(d.name)")
            self.info = QSInfo(kind: .sending, text: sendingText)
        }
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let linkRoot = NotesStore.root
            func attempt() -> Int {
                guard let addr = Self.address(for: d) else { return 0 }
                return RustShare.send(files, toAddress: addr, toLink: toLink, linkRoot: linkRoot)
            }
            var okCount = attempt()
            if okCount == 0 { Self.forgetAddress(d); okCount = attempt() }     // saklanan adres eskimiş olabilir: bir kez yeniden çöz
            DispatchQueue.main.async { self.sendingTo.remove(d.id) }
            if okCount == files.count {
                post(.sent, files.count == 1 ? L("Gönderildi: \(first) → \(d.name)", "Sent: \(first) → \(d.name)") : L("\(okCount) dosya gönderildi → \(d.name)", "\(okCount) files sent → \(d.name)"))
                flash([d.id], ok: true)
                // Paylaşım bitince Hızlı Paylaş kendiliğinden kapanır (başka gönderim sürmüyorsa)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [self] in
                    if sendingTo.isEmpty { stop() }
                }
            } else {
                post(.failed, L("Gönderilemedi (\(files.count - okCount) dosya) → \(d.name)", "Could not send (\(files.count - okCount) files) → \(d.name)"))
                flash([d.id], ok: false)
            }
        }
    }

    // MARK: Link eşitleme (Rust: sync::run)

    /// Bu Mac'in ağda yayınlanan adı; karşı cihazlarda bu adla bir klasör açılır, orada bu Mac'in .url/.txt dosyaları durur.
    /// `Host.current()` yavaştır (ağ adı sorgusu yapabilir); bir kez okunur.
    static let deviceName: String = Host.current().localizedName ?? "Mac"

    /// Paylaşım ekranındaki ⇄ simgesi: açık cihazlarla ~/Link klasörünü eşitler. Bu Mac'in dosyaları karşıda kendi adlı
    /// klasörüne, karşıdakilerin dosyaları burada onların adlı klasörüne gider; hiçbir şey silinmez ya da taşınmaz.
    /// `auto`: açılıştaki otomatik eşitleme; sonucu "ON" yazısının rengi gösterir (başarılı yeşil, hata kırmızı).
    func sync(with devices: [QSDevice], auto: Bool = false) {
        guard !syncing else { return }
        guard !devices.isEmpty else { if !auto { post(.failed, L("Açık cihaz bulunamadı", "No open device found")); flashSync(ok: false) }; return }
        syncing = true
        if !auto { post(.sending, L("Eşitleniyor…", "Syncing…")) }
        let targets = devices
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            var peers: [(name: String, addr: String)] = []
            var errs: [String] = []
            for d in targets {
                if let a = Self.address(for: d) { peers.append((d.name, a)) }
                else { errs.append("\(d.name): " + L("bağlantı kurulamadı", "could not connect")) }
            }
            var ok = false
            var moved = false
            var text = errs.first ?? L("Açık cihaz bulunamadı", "No open device found")
            if !peers.isEmpty, let r = RustShare.sync(me: Self.deviceName, linkRoot: NotesStore.root, peers: peers) {
                moved = r.sent + r.got > 0
                ok = r.ok && errs.isEmpty
                text = errs.isEmpty ? r.message : r.message + "\n" + errs[0]
            }
            if !ok { for d in targets { Self.forgetAddress(d) } }
            DispatchQueue.main.async {
                self.syncing = false
                if auto && !ok { self.autoSynced.subtract(targets.map { $0.id }) }   // başarısız: sonraki cihaz listesi güncellemesinde yeniden dener
                NotificationCenter.default.post(name: .notesChangedBySync, object: nil)
            }
            NSLog("[Plan] otomatik=%d ok=%d moved=%d: %@", auto ? 1 : 0, ok ? 1 : 0, moved ? 1 : 0, text)
            if auto && ok && !moved { flashSync(ok: true); return }   // otomatik, aktarılacak bir şey yoktu: bilgi satırı yok, ama "ON" yeşil olur
            post(ok ? .sent : .failed, text)
            flashSync(ok: ok)                                  // sonuç "ON" yazısının rengiyle gösterilir
        }
    }

    // MARK: Rust olayları

    private func handle(_ e: RustShare.Event) {
        switch e {
        case .receiving(let n): post(.receiving, L("Alınıyor: \(n)", "Receiving: \(n)"))
        case .received(let n, let folder): post(.received, L("Alındı: \(n)", "Received: \(n)"), folder: folder); flashAll(ok: true)
        case .failed(let n): post(.failed, L("Alma yarım kaldı: \(n)", "Transfer incomplete: \(n)")); flashAll(ok: false)
        case .notesChanged:
            // Eşitleme ~/Link içeriğini değiştirdi: açık Notlarım penceresi listeyi yeniler.
            DispatchQueue.main.async { NotificationCenter.default.post(name: .notesChangedBySync, object: nil) }
        }
    }

    /// Bildirim (HUD) yok: sonuç, cihaz satırındaki klasör simgesinin rengiyle gösterilir (olumlu yeşil, olumsuz kırmızı; 3 sn).
    func flash(_ ids: [String], ok: Bool) {
        DispatchQueue.main.async {
            for id in ids {
                self.folderState[id] = ok
                self.folderResets[id]?.cancel()
                let w = DispatchWorkItem { [weak self] in self?.folderState[id] = nil }
                self.folderResets[id] = w
                DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: w)
            }
        }
    }

    /// Eşitleme sonucu: "ON" yazısı 3 sn yeşil (başarılı) ya da kırmızı (başarısız) olur.
    func flashSync(ok: Bool) {
        DispatchQueue.main.async {
            self.syncState = ok
            self.syncReset?.cancel()
            let w = DispatchWorkItem { [weak self] in self?.syncState = nil }
            self.syncReset = w
            DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: w)
        }
    }

    /// Alma olaylarında gönderen cihaz bilinmez: listedeki tüm cihaz simgeleri renklenir.
    func flashAll(ok: Bool) {
        DispatchQueue.main.async { self.flash(self.devices.map { $0.id }, ok: ok) }
    }

    func post(_ kind: QSInfo.Kind, _ s: String, folder: URL? = nil) {
        DispatchQueue.main.async { self.info = QSInfo(kind: kind, text: s, folder: folder) }
    }
}
