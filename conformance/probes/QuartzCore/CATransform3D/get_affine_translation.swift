// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func affineValues(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_get_affine_translation(_ r: Recorder) {
    r.record("components", affineValues(CATransform3DGetAffineTransform(CATransform3DMakeTranslation(-8, 9, 0))))
}
