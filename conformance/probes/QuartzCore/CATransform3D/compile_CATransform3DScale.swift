// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DScale(_ r: Recorder) {
    let _: (CATransform3D, CGFloat, CGFloat, CGFloat) -> CATransform3D = CATransform3DScale
    r.record("compiled", true)
}
