// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_size_application_3(_ r: Recorder) {
    let v = CGSize(width: 2, height: 5).applying(CGAffineTransform(scaleX: -2, y: 3))
    r.record("size", [Double(v.width), Double(v.height)])
}
