// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_component_composition_rounding(_ r: Recorder) {
    let c = CGAffineTransformComponents(scale: CGSize(width: 1.3, height: 1.7), horizontalShear: 0.7, rotation: 0.7)
    let t = CGAffineTransform(c)
    let matrix = [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
    r.record("matrix", matrix)
    r.record("matrixBits", matrix.map { String($0.bitPattern, radix: 16) })
}
