// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func describeColor_shadow_color_set_to_nil(_ r: Recorder, _ key: String, _ value: Any?) {
    r.record("\(key).isNil", value == nil)
    guard let value else { return }
    r.record("\(key).isUIColor", value is UIColor)
    guard let color = value as? UIColor else { return }
    r.record("\(key).model", color.cgColor.colorSpace?.model.rawValue)
    r.record("\(key).space", color.cgColor.colorSpace?.name as String?)
    r.record("\(key).components", color.cgColor.components ?? [], as: .color)
}

func probe_UIKit_TextAttributes_shadow_color_set_to_nil(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowColor = nil
    describeColor_shadow_color_set_to_nil(r, "cleared", shadow.shadowColor)
    shadow.shadowColor = UIColor.blue
    shadow.shadowColor = nil
    describeColor_shadow_color_set_to_nil(r, "clearedAgain", shadow.shadowColor)
}
