// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_negative_values(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: -4, height: -0.5)
    shadow.shadowBlurRadius = -3
    r.record("offset", shadow.shadowOffset)
    r.record("blur", shadow.shadowBlurRadius)
}
