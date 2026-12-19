// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DMakeAffineTransform(_ r: Recorder) {
    let _: (CGAffineTransform) -> CATransform3D = CATransform3DMakeAffineTransform
    r.record("compiled", true)
}
