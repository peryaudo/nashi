// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func describeColor_shadow_set_values(_ r: Recorder, _ key: String, _ value: Any?) {
    r.record("\(key).isNil", value == nil)
    guard let value else { return }
    r.record("\(key).isUIColor", value is UIColor)
    guard let color = value as? UIColor else { return }
    r.record("\(key).model", color.cgColor.colorSpace?.model.rawValue)
    r.record("\(key).space", color.cgColor.colorSpace?.name as String?)
    r.record("\(key).components", color.cgColor.components ?? [], as: .color)
}

func probe_UIKit_TextAttributes_shadow_set_values(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: 2.5, height: 7)
    shadow.shadowBlurRadius = 3.25
    let set = UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5)
    shadow.shadowColor = set
    r.record("offset", shadow.shadowOffset)
    r.record("blur", shadow.shadowBlurRadius)
    r.record("sameColor", (shadow.shadowColor as? UIColor) === set)
    describeColor_shadow_set_values(r, "color", shadow.shadowColor)
}
