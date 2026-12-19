// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_quartz_cabin_cloud(_ r: Recorder) {
    let v = CGPoint(x: CGFloat.infinity, y: -6).applying(CGAffineTransform.identity)
    r.record("point", [Double(v.x), Double(v.y)])
}
