// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_size(_ r: Recorder) {
    let v = CGSize(width: 0, height: -4).applying(CGAffineTransform.identity)
    r.record("size", [Double(v.width), Double(v.height)])
}
