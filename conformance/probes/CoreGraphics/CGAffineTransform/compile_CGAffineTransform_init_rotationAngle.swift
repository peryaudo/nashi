// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init_rotationAngle(_ r: Recorder) {
    let _: (CGFloat) -> CGAffineTransform = CGAffineTransform.init(rotationAngle:)
    r.record("compiled", true)
}
