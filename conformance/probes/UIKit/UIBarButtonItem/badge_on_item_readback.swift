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
func probe_UIKit_UIBarButtonItem_badge_on_item_readback(_ r: Recorder) {
    let item = UIBarButtonItem()
    var badge = UIBarButtonItem.Badge.count(12)
    item.badge = badge
    r.record("string", item.badge?.stringValue)
    r.record("equal", item.badge == badge)
    badge.foregroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    r.record("copyUnchanged", item.badge?.foregroundColor == nil)
    item.badge?.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    color(r, "modified", item.badge?.backgroundColor)
    item.badge = nil
    r.record("cleared", item.badge == nil)
}
