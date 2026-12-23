// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_color_core_graphics_value(_ r: Recorder) {
    let shadow = NSShadow()
    let color = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [1, 0.5, 0, 1])!
    shadow.shadowColor = UIColor(cgColor: color)
    let value = shadow.shadowColor as? UIColor
    r.record("isUIColor", value != nil)
    r.record("model", value?.cgColor.colorSpace?.model.rawValue)
    r.record("components", value?.cgColor.components ?? [], as: .color)
}
