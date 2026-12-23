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
    func made(_ width: CGFloat, _ blur: CGFloat) -> NSShadow {
        let value = NSShadow()
        value.shadowOffset = CGSize(width: width, height: 0)
        value.shadowBlurRadius = blur
        return value
    }
    for (name, width, radius) in [("nanBlur", CGFloat(0), CGFloat.nan), ("nanWidth", CGFloat.nan, CGFloat(0))] {
        let first = made(width, radius)
        let second = made(width, radius)
        r.record("\(name).equal", first.isEqual(second))
        r.record("\(name).itself", first.isEqual(first))
        r.record("\(name).hashEqual", first.hash == second.hash)
    }
}
