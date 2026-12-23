// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_color_core_graphics_value(_ r: Recorder) {
    let shadow = NSShadow()
    let color = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [1, 0.5, 0, 1])!
    shadow.shadowColor = color
    if let value = shadow.shadowColor {
        r.record("isNil", false)
        r.record("same", (value as AnyObject) === (color as AnyObject))
        r.record("isUIColor", value is UIColor)
    } else {
        r.record("isNil", true)
    }
}
