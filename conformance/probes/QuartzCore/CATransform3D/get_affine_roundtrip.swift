// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func affineValues(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_get_affine_roundtrip(_ r: Recorder) {
    let inputs = [CGAffineTransform(a: 2, b: 3, c: 5, d: 7, tx: 11, ty: 13), .identity, CGAffineTransform(a: -0.0, b: .nan, c: .infinity, d: -.infinity, tx: -0.0, ty: 7)]
    for (index, input) in inputs.enumerated() {
        let a = CATransform3DGetAffineTransform(CATransform3DMakeAffineTransform(input))
        r.record("components_\(index)", affineValues(a))
        r.record("bits_\(index)", affineValues(a).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) })
    }
}
