// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_type_CATransform3D(_ r: Recorder) {
    let _: CATransform3D.Type = CATransform3D.self
    r.record("compiled", true)
}
