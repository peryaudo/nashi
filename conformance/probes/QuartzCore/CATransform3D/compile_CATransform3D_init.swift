// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3D_init(_ r: Recorder) {
    let _: () -> CATransform3D = CATransform3D.init
    r.record("compiled", true)
}
