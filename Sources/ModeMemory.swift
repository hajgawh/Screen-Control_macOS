import CoreGraphics
import Foundation

// Logical dimensions alone cannot distinguish HiDPI from native 1× modes.
struct ModeKey: Equatable {
    let width, height, pixelsWide, pixelsHigh, milliHz: Int

    init(_ mode: CGDisplayMode) {
        width = mode.width
        height = mode.height
        pixelsWide = mode.pixelWidth
        pixelsHigh = mode.pixelHeight
        milliHz = Int((mode.refreshRate * 1000).rounded())
    }
}

struct ModeMemory {
    let id: ID
    private let identity: [UInt32]
    private static func identity(_ id: ID) -> [UInt32] {
        [CGDisplayVendorNumber(id), CGDisplayModelNumber(id), CGDisplaySerialNumber(id)]
    }
    private let key: ModeKey
    private let originalID: Int32

    init?(_ display: Display) {
        guard display.usable, !display.builtIn,
              let mode = CGDisplayCopyDisplayMode(display.id) else { return nil }
        identity = Self.identity(display.id)
        id = display.id
        key = ModeKey(mode)
        originalID = mode.ioDisplayModeID
    }

    func candidate() -> CGDisplayMode? {
        let options = [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary
        let modes = CGDisplayCopyAllDisplayModes(id, options) as? [CGDisplayMode] ?? []
        let matches = modes.filter { ModeKey($0) == key }
        return matches.first { $0.ioDisplayModeID == originalID } ?? (matches.count == 1 ? matches.first : nil)
    }

    private var current: ModeKey? {
        guard CGDisplayIsOnline(id) != 0, CGDisplayIsActive(id) != 0,
              CGDisplayIsAsleep(id) == 0, CGDisplayIsInMirrorSet(id) == 0,
              Self.identity(id) == identity else { return nil }
        return CGDisplayCopyDisplayMode(id).map(ModeKey.init)
    }

    // One bounded reconciliation per topology change. Never watch or override
    // later user changes, and never substitute a nearby resolution.
    static func reconcile(_ snapshots: [ModeMemory]) throws {
        guard !snapshots.isEmpty else { return }
        var attempts = [ID: Int]()
        for tick in 0..<10 {
            usleep(150_000)
            guard tick >= 2 && tick < 8 else { continue }
            for snapshot in snapshots {
                guard let now = snapshot.current, now != snapshot.key,
                      attempts[snapshot.id, default: 0] < 2,
                      let mode = snapshot.candidate() else { continue }
                attempts[snapshot.id, default: 0] += 1
                _ = CGDisplaySetDisplayMode(snapshot.id, mode, nil)
            }
        }
        for snapshot in snapshots where snapshot.current != snapshot.key {
            throw Failure(tr("切屏已完成，但未确认外屏 #\(snapshot.id) 恢复原缩放和刷新率。请检查显示器设置。",
                             "Switched displays, but could not verify scaling and refresh rate on #\(snapshot.id). Check Displays settings."))
        }
    }
}
