import AppKit

let chinese = ProcessInfo.processInfo.environment["SCREEN_LANG"].map { $0 == "zh" } ?? (Locale.preferredLanguages.first?.hasPrefix("zh") == true)
func tr(_ zh: String, _ en: String) -> String { chinese ? zh : en }

typealias ID = CGDirectDisplayID
struct Failure: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}
func check(_ code: CGError, _ step: String) throws {
    if code != .success { throw Failure("\(step) (\(code.rawValue))") }
}

struct Display: Identifiable {
    let id: ID
    let online: Bool
    let usable: Bool
    let title: String
    var name = ""
    var mode = ""
    var builtIn = false
    var primary = false
}

func permitOff(_ id: ID, in list: [Display]) throws {
    guard list.contains(where: { $0.id == id && $0.online }),
          list.contains(where: { $0.id != id && $0.usable }) else {
        throw Failure(tr("目标已离线，或没有另一块活动的非镜像屏幕。", "Keep another active, non-mirrored display connected."))
    }
}

class Controller {
    typealias Enumerate = @convention(c) (UInt32, UnsafeMutablePointer<ID>, UnsafeMutablePointer<UInt32>) -> CGError
    typealias Enable = @convention(c) (CGDisplayConfigRef, ID, Bool) -> CGError
    let enumerate: Enumerate
    let enable: Enable

    init() throws {
        guard let lib = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW),
              let a = dlsym(lib, "CGSGetDisplayList"),
              let b = dlsym(lib, "CGSConfigureDisplayEnabled") else {
            throw Failure(tr("当前系统缺少所需的 SkyLight 接口", "Required SkyLight functions unavailable."))
        }
        enumerate = unsafeBitCast(a, to: Enumerate.self)
        enable = unsafeBitCast(b, to: Enable.self)
    }

    // SkyLight also returns unpopulated slots. Keep previously seen screens
    // accessible even if the driver drops their metadata on disconnect.
    var known = Set<ID>()
    var previous = [ID: Display]()
    func list() throws -> [Display] {
        var ids = [ID](repeating: 0, count: 64)
        var count: UInt32 = 0
        try check(enumerate(64, &ids, &count), tr("读取屏幕", "Read displays"))
        return ids.prefix(Int(count)).filter { $0 != 0 }.map { id in
            let online = CGDisplayIsOnline(id) != 0
            if online || CGDisplayVendorNumber(id) != 0 { known.insert(id) }
            let usable = online && CGDisplayIsActive(id) != 0 && CGDisplayIsAsleep(id) == 0
                && CGDisplayIsInMirrorSet(id) == 0
            let builtIn = online ? CGDisplayIsBuiltin(id) != 0 : previous[id]?.builtIn ?? (CGDisplayIsBuiltin(id) != 0)
            let name = NSScreen.screens.first {
                ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value == id
            }?.localizedName ?? previous[id]?.name ?? tr("显示器", "Display")
            var modeText = ""
            if online, let mode = CGDisplayCopyDisplayMode(id) {
                modeText = "\(mode.width) × \(mode.height)"
                if mode.pixelWidth > mode.width { modeText += " HiDPI" }
                if mode.refreshRate > 0 { modeText += String(format: " · %.0f Hz", mode.refreshRate) }
            }
            let state = online ? tr("在线", "Online") : tr("离线", "Offline")
            let display = Display(id: id, online: online, usable: usable,
                                  title: "#\(id)  \(name) · \(state)  \(modeText)",
                                  name: name, mode: modeText, builtIn: builtIn, primary: CGMainDisplayID() == id)
            previous[id] = display
            return display
        }
    }

    // The CLI waits for verification. The panel can perform it off the main thread.
    var reconcileModes: ([ModeMemory]) throws -> Void = ModeMemory.reconcile

    func set(_ id: ID, on: Bool) throws {
        let screens = try list()
        guard let target = screens.first(where: { $0.id == id }) else {
            throw Failure(tr("找不到 #\(id)，请刷新列表。如无法恢复，请重新插拔外屏或合盖再开盖。", "Missing #\(id). Replug the display or close and reopen the lid."))
        }
        if target.online == on { return }
        if !on { try permitOff(id, in: screens) }
        let retained = screens.filter { $0.id != id }.compactMap(ModeMemory.init)
        var config: CGDisplayConfigRef?
        try check(CGBeginDisplayConfiguration(&config), tr("开始配置", "Start configuration"))
        guard let config else { throw Failure(tr("无法创建配置", "Could not create configuration")) }
        let result = enable(config, id, on)
        if result != .success { CGCancelDisplayConfiguration(config) }
        try check(result, tr("切换显示器", "Switch display"))
        try check(CGCompleteDisplayConfiguration(config, .forSession), tr("提交配置", "Apply configuration"))
        for _ in 0..<25 {
            usleep(100_000)
            if (CGDisplayIsOnline(id) != 0) == on {
                try reconcileModes(retained)
                return
            }
        }
        throw Failure(tr("未确认 #\(id) 状态改变，请检查实际画面。", "Could not verify #\(id). Check the display."))
    }

    func trial(_ id: ID) throws -> Process {
        try permitOff(id, in: list())
        let helper = Process()
        helper.executableURL = Bundle.main.executableURL
        helper.arguments = ["recover", String(id)]
        try helper.run()
        try set(id, on: false)
        return helper
    }

    func restore() throws {
        // Serialize mode verification when restoring several displays in one command.
        let handler = reconcileModes
        defer { reconcileModes = handler }
        let offline = try list().filter { !$0.online && known.contains($0.id) }
        if offline.count > 1 { reconcileModes = ModeMemory.reconcile }
        var errors = [String]()
        for display in offline {
            do { try set(display.id, on: true) }
            catch { errors.append(error.localizedDescription) }
        }
        if !errors.isEmpty { throw Failure(errors.joined(separator: "\n")) }
    }
}
