// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_default_initializer_point(_ r: Recorder) {
    let v = CGPoint(x: 2, y: -5).applying(CGAffineTransform())
    r.record("point", [Double(v.x), Double(v.y)])
}
