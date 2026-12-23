// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func describeColor_shadow_default_values(_ r: Recorder, _ key: String, _ value: Any?) {
    r.record("\(key).isNil", value == nil)
    guard let value else { return }
    r.record("\(key).isUIColor", value is UIColor)
    guard let color = value as? UIColor else { return }
    r.record("\(key).model", color.cgColor.colorSpace?.model.rawValue)
    r.record("\(key).space", color.cgColor.colorSpace?.name as String?)
    r.record("\(key).components", color.cgColor.components ?? [], as: .color)
}

func probe_UIKit_TextAttributes_shadow_default_values(_ r: Recorder) {
    let shadow = NSShadow()
    r.record("offset", shadow.shadowOffset)
    r.record("blur", shadow.shadowBlurRadius)
    describeColor_shadow_default_values(r, "color", shadow.shadowColor)
}
