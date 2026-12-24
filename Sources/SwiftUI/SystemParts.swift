// SPDX-License-Identifier: Apache-2.0

// What hosted content asks of the parts the system draws, and of the edges at its sides
// (docs/spec/NashiHost/Orientation.md).
import CoreGraphics
import UIKit

@frozen public enum Visibility: Hashable, CaseIterable, Sendable {
    case automatic, visible, hidden
}

extension View {
    public nonisolated func statusBarHidden(_ hidden: Bool = true) -> some View {
        preference(key: StatusBarHiddenKey.self, value: hidden)
    }

    public nonisolated func persistentSystemOverlays(_ visibility: Visibility) -> some View {
        preference(key: SystemOverlaysHiddenKey.self, value: visibility == .hidden)
    }
}

// One view that hides a part hides it.
private struct StatusBarHiddenKey: PreferenceKey {
    static var defaultValue: Bool { false }
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = nextValue() || value }
}

private struct SystemOverlaysHiddenKey: PreferenceKey {
    static var defaultValue: Bool { false }
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = nextValue() || value }
}

internal struct SystemPartsPreference {
    var statusBarHidden = false
    var overlaysHidden = false

    init() {}
    init(_ value: (ObjectIdentifier) -> Any?) {
        statusBarHidden = value(ObjectIdentifier(StatusBarHiddenKey.self)) as? Bool ?? false
        overlaysHidden = value(ObjectIdentifier(SystemOverlaysHiddenKey.self)) as? Bool ?? false
    }
}

// The span of a container's content between the sides' safe area, and of the frame that
// reaches the screen's edges behind it.
internal func horizontalSpan(_ rect: CGRect, host: CGRect, safe: UIEdgeInsets)
    -> (frame: ClosedRange<CGFloat>, content: ClosedRange<CGFloat>) {
    let safeLeft = host.minX + safe.left, safeRight = host.maxX - safe.right
    let frameLeft = safe.left > 0 && rect.minX <= safeLeft ? min(rect.minX, host.minX) : rect.minX
    let frameRight = safe.right > 0 && rect.maxX >= safeRight ? max(rect.maxX, host.maxX) : rect.maxX
    let contentLeft = max(rect.minX, safeLeft)
    let contentRight = max(contentLeft, min(rect.maxX, safeRight))
    return (frameLeft...max(frameLeft, frameRight), contentLeft...contentRight)
}
