// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_copy_of_shadow(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: 1, height: 2)
    shadow.shadowBlurRadius = 3
    let tint = UIColor.green
    shadow.shadowColor = tint
    let copy = shadow.copy() as! NSShadow
    r.record("same", copy === shadow)
    r.record("equal", copy == shadow)
    r.record("sameColor", (copy.shadowColor as? UIColor) === tint)
    shadow.shadowOffset = CGSize(width: 9, height: 9)
    shadow.shadowBlurRadius = 9
    shadow.shadowColor = nil
    r.record("offset", copy.shadowOffset)
    r.record("blur", copy.shadowBlurRadius)
    r.record("colorKept", copy.shadowColor != nil)
}
