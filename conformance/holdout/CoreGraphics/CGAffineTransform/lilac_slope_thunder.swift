// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_lilac_slope_thunder(_ r: Recorder) {
    let v = CGSize(width: 8, height: 3).applying(CGAffineTransform(rotationAngle: .pi))
    r.record("size", [Double(v.width), Double(v.height)])
}
