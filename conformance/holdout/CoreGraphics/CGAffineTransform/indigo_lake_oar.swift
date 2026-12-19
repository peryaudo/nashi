// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_indigo_lake_oar(_ r: Recorder) {
    let v = CGSize(width: 2, height: 5).applying(CGAffineTransform(scaleX: 3, y: -4))
    r.record("size", [Double(v.width), Double(v.height)])
}
