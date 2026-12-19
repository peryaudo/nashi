// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_equal_composition(_ r: Recorder) {
    let t = CATransform3DMakeTranslation(3, -5, 7)
    let copy = t
    r.record("results", [CATransform3DEqualToTransform(t, copy), CATransform3DEqualToTransform(t, CATransform3DTranslate(CATransform3DIdentity, 3, -5, 7)), CATransform3DEqualToTransform(t, CATransform3DIdentity)])
}
