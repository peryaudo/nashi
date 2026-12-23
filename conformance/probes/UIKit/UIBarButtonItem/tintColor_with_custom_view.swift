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
func probe_UIKit_UIBarButtonItem_tintColor_with_custom_view(_ r: Recorder) {
    let view = UIView()
    view.tintColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    let item = UIBarButtonItem(customView: view)
    color(r, "itemBefore", item.tintColor)
    item.tintColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    color(r, "view", view.tintColor)
    item.tintColor = nil
    color(r, "viewAfter", view.tintColor)
}
