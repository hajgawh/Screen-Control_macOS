import SwiftUI

final class Model: ObservableObject {
    let controller: Controller
    @Published var screens: [Display] = []
    @Published var message: String?
    @Published var pending: ID?
    @Published var seconds = 0

    @Published var adjusting = false
    @Published var help = false
    private var timer: Timer?
    private var observer: NSObjectProtocol?

    init(_ controller: Controller) {
        self.controller = controller
        controller.reconcileModes = { [weak self] saved in
            guard let self, !saved.isEmpty else { return }
            self.adjusting = true
            DispatchQueue.global(qos: .userInitiated).async {
                let result = Result { try ModeMemory.reconcile(saved) }
                DispatchQueue.main.async {
                    self.adjusting = false
                    if case let .failure(error) = result { self.message = error.localizedDescription }
                    self.refresh()
                }
            }
        }
        refresh()
        observer = NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main) { [weak self] _ in self?.refresh() }
    }

    func refresh() {
        do {
            screens = try controller.list().filter { controller.known.contains($0.id) }
                .sorted { $0.id < $1.id }
        } catch { message = error.localizedDescription }
    }

    func trial(_ display: Display) {
        message = nil
        do {
            let start = Date()
            let helper = try controller.trial(display.id)
            pending = display.id
            seconds = 10
            refresh()
            timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] timer in
                guard let self else { timer.invalidate(); return }
                self.seconds = max(0, 10 - Int(Date().timeIntervalSince(start)))
                if !helper.isRunning {
                    timer.invalidate()
                    self.pending = nil
                    self.refresh()
                    if helper.terminationStatus != 0 || !self.screens.contains(where: { $0.id == display.id && $0.online }) {
                        self.message = tr("未确认恢复，请尝试重新连接或重新插拔。", "Recovery unconfirmed. Reconnect or replug the display.")
                    }
                }
            }
        } catch { message = error.localizedDescription; refresh() }
    }

    func switchDisplay(_ display: Display) {
        if display.online {
            let alert = NSAlert()
            alert.messageText = tr("断开", "Disconnect") + " \(display.name) #\(display.id)?"
            alert.informativeText = tr("不会定时恢复。请确认另一块实体屏幕可用，并先推出连接到显示器的存储设备。",
                                       "No automatic recovery. Check the other physical display and eject storage connected to this monitor first.")
            alert.addButton(withTitle: tr("取消", "Cancel"))
            alert.addButton(withTitle: tr("断开", "Disconnect"))
            guard alert.runModal() == .alertSecondButtonReturn else { return }
        }
        perform { try controller.set(display.id, on: !display.online) }
    }

    func perform(_ work: () throws -> Void) {
        message = nil
        do { try work() } catch { message = error.localizedDescription }
        refresh()
    }
}

struct Panel: View {
    @ObservedObject var model: Model
    let width: CGFloat = 356

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Mark().frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Screen Control").font(.system(size: 16, weight: .semibold))
                    Text(tr("已连接", "Connected") + "  \(model.screens.filter(\.online).count) / \(model.screens.count)")
                        .foregroundStyle(.secondary).font(.callout)
                }
                Spacer()
                Button { model.help.toggle() } label: { Image(systemName: "questionmark.circle") }
                    .help(tr("使用帮助", "Help")).accessibilityLabel(tr("使用帮助", "Help"))
                Button { NSApp.terminate(nil) } label: { Image(systemName: "power") }
                    .help(tr("退出应用", "Quit")).accessibilityLabel(tr("退出应用", "Quit"))
            }.buttonStyle(.plain).font(.title3)
            if model.help {
                Text(tr("试关会在 10 秒后尝试恢复。断开前先推出显示器上的存储设备。若无法恢复，请重新插拔外屏或合盖再开盖。退出应用不会自动重连。",
                        "A test attempts recovery after 10 seconds. Eject monitor storage first. If recovery fails, replug the display or close and reopen the lid. Quitting does not reconnect displays."))
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            if let message = model.message {
                Label(message, systemImage: "exclamationmark.triangle").fixedSize(horizontal: false, vertical: true)
            }
            if let pending = model.pending, !model.screens.contains(where: { $0.id == pending && $0.online }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(tr("试关中 · 预计恢复", "Testing · Recovery in") + " \(model.seconds) s").monospacedDigit()
                    GeometryReader { bar in
                        Capsule().fill(.secondary.opacity(0.2)).overlay(alignment: .leading) {
                            Capsule().fill(Color.accentColor).frame(width: bar.size.width * CGFloat(model.seconds) / 10)
                        }
                    }.frame(height: 5)
                }
            }
            if model.adjusting {
                Text(tr("正在核对外屏缩放和刷新率…", "Checking scaling and refresh rate…"))
                    .font(.callout).foregroundStyle(.secondary)
            }
            if model.screens.isEmpty { Text(tr("未找到屏幕", "No displays found")) }
            if model.screens.count > 3 {
                ScrollView { cards }.frame(height: 300)
            } else { cards }
            HStack {
                Button { model.perform { try model.controller.restore() } } label: {
                    Label(tr("全部恢复", "Restore all"), systemImage: "arrow.uturn.backward")
                }.disabled(model.adjusting || !model.screens.contains { !$0.online })
                Spacer()
                Button { model.message = nil; model.refresh() } label: {
                    Label(tr("刷新", "Refresh"), systemImage: "arrow.clockwise")
                }.keyboardShortcut("r")
            }.buttonStyle(.plain).foregroundStyle(Color.accentColor)
        }.padding(18).frame(width: width).background(Color(nsColor: .windowBackgroundColor))
    }

    var cards: some View {
        VStack(spacing: 10) {
            ForEach(model.screens) { screen in
                let allowed = (try? permitOff(screen.id, in: model.screens)) != nil
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: screen.builtIn ? "laptopcomputer" : "display")
                            .font(.system(size: 22)).frame(width: 30)
                            .foregroundStyle(screen.online ? Color.accentColor : .secondary)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(screen.name).fontWeight(.semibold).lineLimit(1).help(screen.name)
                            Text("#\(screen.id)  " + (screen.online ? screen.mode : tr("已断开", "Disconnected")))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 2)
                        Text(screen.online && screen.primary ? tr("主屏", "Main") : screen.online ? tr("在线", "Online") : tr("离线", "Offline"))
                            .font(.caption.bold()).foregroundStyle(screen.online ? Color.primary : .secondary)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background((screen.online ? Color.mint : .gray).opacity(0.19), in: Capsule())
                    }
                    if screen.online && allowed {
                        HStack {
                            Button(tr("试关 10 秒", "Test for 10s")) { model.trial(screen) }
                                .help(tr("请先推出连接到显示器的存储设备", "Eject storage attached to this display first"))
                                .accessibilityHint(screen.name)
                            Spacer()
                            Button(tr("断开…", "Disconnect…")) { model.switchDisplay(screen) }
                                .accessibilityHint(screen.name)
                        }.disabled(model.pending != nil)
                    } else if screen.online {
                        Label(tr("保留此屏幕以便操作", "Kept on for access"), systemImage: "lock")
                            .foregroundStyle(.secondary).font(.callout)
                    } else {
                        Button(tr("立即连接", "Reconnect now")) { model.switchDisplay(screen) }
                            .buttonStyle(.borderedProminent).accessibilityHint(screen.name)
                    }
                }.disabled(model.adjusting).padding(14).background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

final class PanelController: NSObject {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let popover = NSPopover()
    let model: Model

    init(_ controller: Controller) {
        model = Model(controller)
        super.init()
        item.button?.image = NSImage(systemSymbolName: "display.2", accessibilityDescription: "Screen Control")
        item.button?.toolTip = "Screen Control"
        item.button?.target = self
        item.button?.action = #selector(toggle)
        popover.behavior = .transient
        let host = NSHostingController(rootView: Panel(model: model))
        host.sizingOptions = [.preferredContentSize]
        popover.contentViewController = host
    }

    @objc func toggle() {
        guard let button = item.button else { return }
        if popover.isShown { popover.performClose(nil); return }
        model.refresh()
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }
}
