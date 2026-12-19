// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_transform_text(_ r: Recorder) {
    let t = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    r.record("description", String(describing: t))
    r.record("interpolation", "\(t)")
}
