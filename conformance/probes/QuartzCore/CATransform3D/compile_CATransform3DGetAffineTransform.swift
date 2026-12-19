// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DGetAffineTransform(_ r: Recorder) {
    let _: (CATransform3D) -> CGAffineTransform = CATransform3DGetAffineTransform
    r.record("compiled", true)
}
