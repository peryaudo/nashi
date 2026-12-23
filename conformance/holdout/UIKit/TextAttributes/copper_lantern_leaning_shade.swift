// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_copper_lantern_leaning_shade(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: 0.125, height: -11)
    shadow.shadowBlurRadius = 14.75
    let tint = UIColor(white: 0.5, alpha: 0.25)
    shadow.shadowColor = tint
    r.record("offset", shadow.shadowOffset)
    r.record("blur", shadow.shadowBlurRadius)
    r.record("sameTint", (shadow.shadowColor as? UIColor) === tint)
    r.record("components", (shadow.shadowColor as? UIColor)?.cgColor.components ?? [], as: .color)
}
