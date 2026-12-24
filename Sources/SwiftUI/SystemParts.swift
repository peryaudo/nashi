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

// How far the background of a container in `rect` reaches: past the safe area on each side
// where the container meets it, to the edge of its host, which is the screen or a sheet.
// A keyboard that is up counts into the safe area's bottom.
internal func backgroundReach(_ rect: CGRect, host: CGRect, safe: UIEdgeInsets) -> CGRect {
    let left = rect.minX <= host.minX + safe.left ? min(rect.minX, host.minX) : rect.minX
    let right = rect.maxX >= host.maxX - safe.right ? max(rect.maxX, host.maxX) : rect.maxX
    let top = rect.minY <= host.minY + safe.top ? min(rect.minY, host.minY) : rect.minY
    let bottom = meetsBottom(rect, host: host, inset: safe.bottom) ? max(rect.maxY, host.maxY) : rect.maxY
    return CGRect(x: left, y: top, width: max(0, right - left), height: max(0, bottom - top))
}

internal func meetsBottom(_ rect: CGRect, host: CGRect, inset: CGFloat) -> Bool {
    rect.maxY >= host.maxY - inset
}
