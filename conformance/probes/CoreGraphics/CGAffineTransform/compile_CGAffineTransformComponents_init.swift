// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_init(_ r: Recorder) {
    let _: () -> CGAffineTransformComponents = { CGAffineTransformComponents() }
    r.record("compiled", true)
}
