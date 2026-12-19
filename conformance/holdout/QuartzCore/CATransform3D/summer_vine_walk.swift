// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func affineValues(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_summer_vine_walk(_ r: Recorder) {
    let t = CATransform3DMakeAffineTransform(CGAffineTransform(a: 4, b: -1, c: 7, d: 9, tx: -8, ty: 2))
    r.record("components", affineValues(CATransform3DGetAffineTransform(t)))
}
