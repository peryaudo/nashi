// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addCurve_to_control1_control2(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint, CGPoint, CGPoint) -> Void = CGContext.addCurve(to:control1:control2:)
    r.record("compiles", true)
}
