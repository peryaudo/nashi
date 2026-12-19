// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_outside_alpha_getWhite(_ r: Recorder) {
    let base = CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let sources = [base.copy(alpha: -0.5)!, base.copy(alpha: 1.5)!]
    for (index, source) in sources.enumerated() {
        let color = UIColor(cgColor: source)
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        let ok = color.getWhite(&v0, alpha: &v1)
        let values = [v0, v1]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}
