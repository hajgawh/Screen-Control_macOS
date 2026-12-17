import SwiftUI

@MainActor func renderAssets() {
    _ = NSApplication.shared
    func save<V: View>(_ view: V, _ path: String) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let cg = renderer.cgImage,
              let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            fatalError("Preview rendering failed")
        }
        try! png.write(to: URL(fileURLWithPath: path))
    }
    save(Mark().frame(width: 420, height: 420).padding(46), "build/Icon.png")
    let normal = Model(try! Controller())
    let trial = Model(try! Controller())
    let laptop = Display(id: 1, online: true, usable: true, title: "", name: tr("内建显示器", "Built-in Display"),
                         mode: "1440 × 900 HiDPI · 60 Hz", builtIn: true, primary: true)
    normal.screens = [laptop, Display(id: 3, online: true, usable: true, title: "", name: tr("外接显示器", "External Display"), mode: "2560 × 1440 HiDPI · 60 Hz")]
    trial.screens = [laptop, Display(id: 3, online: false, usable: false, title: "", name: tr("外接显示器", "External Display"))]
    trial.pending = 3
    trial.seconds = 6
    let hero = HStack(spacing: 28) {
        Panel(model: normal).clipShape(RoundedRectangle(cornerRadius: 20)).environment(\.colorScheme, .light)
        Panel(model: trial).clipShape(RoundedRectangle(cornerRadius: 20)).environment(\.colorScheme, .dark)
    }.shadow(color: .black.opacity(0.2), radius: 12, y: 6).padding(36)
        .background(LinearGradient(colors: [.cyan.opacity(0.32), .indigo.opacity(0.45)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
    save(hero, chinese ? "docs/hero.png" : "docs/hero.en.png")
}

@MainActor func checkPanel() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let panel = PanelController(try! Controller())
    app.finishLaunching()
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    panel.toggle()
    RunLoop.main.run(until: Date().addingTimeInterval(0.6))
    print(panel.popover.isShown, panel.popover.contentViewController!.view.fittingSize)
    let initial = panel.popover.contentViewController!.view.frame.size
    panel.model.help = true
    RunLoop.main.run(until: Date().addingTimeInterval(0.6))
    let expanded = panel.popover.contentViewController!.view.frame.size
    print("Panel", initial, "Help", expanded)
    panel.popover.performClose(nil)
    if initial.width < 350 || expanded.height <= initial.height { exit(1) }
}
