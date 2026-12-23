// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_nonfinite_values(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: CGFloat.nan, height: CGFloat.infinity)
    shadow.shadowBlurRadius = .nan
    r.record("offset", shadow.shadowOffset)
    r.record("nanBlur", shadow.shadowBlurRadius)
    shadow.shadowBlurRadius = .infinity
    r.record("infiniteBlur", shadow.shadowBlurRadius)
    shadow.shadowBlurRadius = -.infinity
    r.record("negativeInfiniteBlur", shadow.shadowBlurRadius)
}
