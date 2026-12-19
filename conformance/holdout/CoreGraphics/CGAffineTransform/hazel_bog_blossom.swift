// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_hazel_bog_blossom(_ r: Recorder) {
    let v = CGSize(width: -4, height: 7).applying(CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11))
    r.record("size", [Double(v.width), Double(v.height)])
}
