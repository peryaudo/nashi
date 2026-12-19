// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DInvert(_ r: Recorder) {
    let _: (CATransform3D) -> CATransform3D = CATransform3DInvert
    r.record("compiled", true)
}
