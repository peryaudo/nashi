// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_quiet_curtain_fall(_ r: Recorder) {
    let a = CATransform3D(m11: 4, m12: 3, m13: 2, m14: 1, m21: 8, m22: 7, m23: 6, m24: 5, m31: 12, m32: 11, m33: 10, m34: 9, m41: 16, m42: 15, m43: 14, m44: 13)
    var b = a
    b.m43 = b.m43.nextUp
    r.record("result", CATransform3DEqualToTransform(a, b))
}
