// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_type_CGGradient(_ r: Recorder) {
    let _: CGGradient.Type = CGGradient.self
    r.record("compiles", true)
}
