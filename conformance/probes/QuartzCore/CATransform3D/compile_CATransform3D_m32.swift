// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3D_m32(_ r: Recorder) {
    let _: WritableKeyPath<CATransform3D, CGFloat> = \CATransform3D.m32
    r.record("compiled", true)
}
