// SPDX-License-Identifier: Apache-2.0

// The appearance of the device (docs/spec/NashiHost/SessionRequests.md, "Appearance").
import Foundation
internal import Synchronization

/// Light unless the session asked for dark. `nashi set appearance` changes it while the app runs.
internal enum DeviceAppearance {
    private struct State {
        var style: UIUserInterfaceStyle
        var changes = 0
    }

    private static let state = Mutex(State(style: launchStyle()))

    static var style: UIUserInterfaceStyle { state.withLock { $0.style } }
    /// How often the appearance has changed: what a view detached meanwhile compares.
    static var changes: Int { state.withLock { $0.changes } }

    private static func launchStyle() -> UIUserInterfaceStyle {
        switch ProcessInfo.processInfo.environment["NASHI_APPEARANCE"] {
        case nil, "light": return .light
        case "dark": return .dark
        case let other?: fatalError("NASHI_APPEARANCE is neither light nor dark: \(other)")
        }
    }

    @MainActor
    static func change(to style: UIUserInterfaceStyle) {
        let changed = state.withLock {
            guard $0.style != style else { return false }
            $0.style = style
            $0.changes += 1
            return true
        }
        guard changed else { return }
        for window in UIApplication.shared.windows { window.userInterfaceStyleDidChange() }
    }
}
