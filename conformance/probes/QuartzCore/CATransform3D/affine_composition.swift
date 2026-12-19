// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_affine_composition(_ r: Recorder) {
    let a = CATransform3DMakeRotation(.pi / 3, 0, 0, 1)
    let b = CATransform3DMakeTranslation(3, 4, 0)
    r.record("affine", CATransform3DIsAffine(CATransform3DConcat(a, b)))
    r.record("depth", CATransform3DIsAffine(CATransform3DMakeScale(1, 1, 2)))
}
