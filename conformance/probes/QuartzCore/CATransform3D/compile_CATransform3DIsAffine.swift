// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DIsAffine(_ r: Recorder) {
    let _: (CATransform3D) -> Bool = CATransform3DIsAffine
    r.record("compiled", true)
}
