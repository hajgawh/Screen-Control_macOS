import AppKit

let args = Array(CommandLine.arguments.dropFirst())
do {
    let controller = try Controller()
    switch args.first {
    case nil, "menu":
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let menu = PanelController(controller)
        withExtendedLifetime(menu) { app.run() }
#if PREVIEW
    case "preview": MainActor.assumeIsolated { renderAssets() }
    case "check-panel": MainActor.assumeIsolated { checkPanel() }
#endif
    case "list":
        for screen in try controller.list() where controller.known.contains(screen.id) { print(screen.title) }
    case "restore": try controller.restore()
    case "self-check":
        let a = Display(id: 1, online: true, usable: true, title: "")
        let b = Display(id: 2, online: true, usable: true, title: "")
        let c = Display(id: 3, online: true, usable: false, title: "")
        try permitOff(1, in: [a,b])
        for list in [[a], [a,c], [b]] {
            guard (try? permitOff(1, in: list)) == nil else { throw Failure("保护测试失败") }
        }
        for saved in try controller.list().compactMap(ModeMemory.init) {
            guard let mode = saved.candidate(), let current = CGDisplayCopyDisplayMode(saved.id),
                  ModeKey(mode) == ModeKey(current) else { throw Failure("Mode lookup failed") }
            print("Mode match #\(saved.id): \(mode.ioDisplayModeID)")
        }
        print("OK")
    case "test", "on", "off", "recover":
        guard args.count == 2, let id = ID(args[1]), id != 0 else { throw Failure("Invalid display ID") }
        if args[0] == "recover" { sleep(10) }
        if args[0] == "test" {
            let helper = try controller.trial(id)
            helper.waitUntilExit()
            exit(helper.terminationStatus)
        } else { try controller.set(id, on: args[0] != "off") }
        print("#\(id) " + (CGDisplayIsOnline(id) != 0 ? "online" : "offline"))
    default: throw Failure("Usage screen list | menu | restore | self-check | (test|on|off) ID")
    }
} catch {
    fputs(error.localizedDescription + "\n", stderr)
    exit(1)
}
