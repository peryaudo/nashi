// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func describeColor_shadow_color_gray_and_extended(_ r: Recorder, _ key: String, _ value: Any?) {
    r.record("\(key).isNil", value == nil)
    guard let value else { return }
    r.record("\(key).isUIColor", value is UIColor)
    guard let color = value as? UIColor else { return }
    r.record("\(key).model", color.cgColor.colorSpace?.model.rawValue)
    r.record("\(key).space", color.cgColor.colorSpace?.name as String?)
    r.record("\(key).components", color.cgColor.components ?? [], as: .color)
}

func probe_UIKit_TextAttributes_shadow_color_gray_and_extended(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowColor = UIColor(white: 0.25, alpha: 0.75)
    describeColor_shadow_color_gray_and_extended(r, "gray", shadow.shadowColor)
    shadow.shadowColor = UIColor(red: 1.25, green: -0.25, blue: 0, alpha: 1)
    describeColor_shadow_color_gray_and_extended(r, "extended", shadow.shadowColor)
    shadow.shadowColor = UIColor.clear
    describeColor_shadow_color_gray_and_extended(r, "clear", shadow.shadowColor)
}
