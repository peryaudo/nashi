// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_hazel_otter_second_printing(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: -6, height: 4)
    shadow.shadowColor = nil
    let copy = shadow.copy() as! NSShadow
    r.record("same", copy === shadow)
    r.record("equal", copy == shadow)
    r.record("colorIsNil", copy.shadowColor == nil)
    copy.shadowBlurRadius = 7
    r.record("originalBlur", shadow.shadowBlurRadius)
    r.record("originalOffset", shadow.shadowOffset)
}
