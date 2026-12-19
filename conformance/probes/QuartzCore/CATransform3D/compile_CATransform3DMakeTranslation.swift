// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3DMakeTranslation(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat) -> CATransform3D = CATransform3DMakeTranslation
    r.record("compiled", true)
}
