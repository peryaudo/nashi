// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DIdentity(_ r: Recorder) {
    let _: CATransform3D = CATransform3DIdentity
    r.record("compiled", true)
}
