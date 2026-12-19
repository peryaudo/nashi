// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_size_application_4(_ r: Recorder) {
    let v = CGSize(width: 2, height: 5).applying(CGAffineTransform.identity)
    r.record("size", [Double(v.width), Double(v.height)])
}
