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
func probe_UIKit_UIBarButtonItem_tintColor_assignment_and_reset(_ r: Recorder) {
    let item = UIBarButtonItem()
    color(r, "initial", item.tintColor)
    item.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.8)
    color(r, "assigned", item.tintColor)
    item.tintColor = nil
    color(r, "reset", item.tintColor)
}
