// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_indigo_glacier_thimble(_ r: Recorder) {
    let item = UIBarButtonItem(customView: UIView())
    func record(_ key: String) {
        guard let shade = item.tintColor else { r.record(key, nil); return }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        if shade.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            r.record(key, [red, green, blue, alpha], as: .color)
        } else {
            r.record(key, "not RGB")
        }
    }
    record("initial")
    item.tintColor = UIColor(red: 0.9, green: 0.1, blue: 0.3, alpha: 0.5)
    record("first")
    item.tintColor = UIColor(red: 0.1, green: 0.7, blue: 0.2, alpha: 1)
    record("second")
    item.tintColor = nil
    record("cleared")
    item.isEnabled = false
    r.record("enabled", item.isEnabled)
}
