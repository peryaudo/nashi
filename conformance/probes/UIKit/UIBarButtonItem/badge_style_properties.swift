// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func color(_ r: Recorder, _ k: String, _ c: UIColor?) {
    guard let c else { r.record(k, nil); return }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    if c.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
        r.record(k, [red, green, blue, alpha], as: .color)
    } else {
        r.record(k, "not RGB")
    }
}

@MainActor
func probe_UIKit_UIBarButtonItem_badge_style_properties(_ r: Recorder) {
    var badge = UIBarButtonItem.Badge.count(4)
    let plain = badge
    badge.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    color(r, "background", badge.backgroundColor)
    r.record("differsByBackground", badge != plain)
    badge.backgroundColor = nil
    badge.foregroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    color(r, "foreground", badge.foregroundColor)
    r.record("differsByForeground", badge != plain)
    badge.foregroundColor = nil
    let font = UIFont.systemFont(ofSize: 9)
    badge.font = font
    r.record("fontKept", badge.font == font)
    r.record("differsByFont", badge != plain)
    badge.font = nil
    r.record("restored", badge == plain)
    r.record("string", badge.stringValue)
}
