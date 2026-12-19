// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DRotate(_ r: Recorder) {
    let _: (CATransform3D, CGFloat, CGFloat, CGFloat, CGFloat) -> CATransform3D = CATransform3DRotate
    r.record("compiled", true)
}
