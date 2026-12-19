// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_components_default_composition(_ r: Recorder) {
    let t = CGAffineTransform(CGAffineTransformComponents())
    r.record("matrix", [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) })
}
