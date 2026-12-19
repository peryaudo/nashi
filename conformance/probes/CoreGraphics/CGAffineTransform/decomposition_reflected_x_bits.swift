// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_decomposition_reflected_x_bits(_ r: Recorder) {
    let t = CGAffineTransform(scaleX: -1, y: 1)
    let c = t.decomposed()
    let recomposed = CGAffineTransform(c)
    let components = [c.scale.width, c.scale.height, c.horizontalShear, c.rotation, c.translation.dx, c.translation.dy].map { Double($0) }
    let matrix = [recomposed.a, recomposed.b, recomposed.c, recomposed.d, recomposed.tx, recomposed.ty].map { Double($0) }
    r.record("components", components)
    r.record("componentBits", components.map { String($0.bitPattern, radix: 16) })
    r.record("matrix", matrix)
    r.record("matrixBits", matrix.map { String($0.bitPattern, radix: 16) })
}
