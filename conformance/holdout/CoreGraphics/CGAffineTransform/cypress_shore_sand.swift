// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_cypress_shore_sand(_ r: Recorder) {
    let v = CGSize(width: 2, height: 5).applying(CGAffineTransform(translationX: -12, y: 3))
    r.record("size", [Double(v.width), Double(v.height)])
}
