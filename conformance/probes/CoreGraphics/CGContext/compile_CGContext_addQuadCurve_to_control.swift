// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addQuadCurve_to_control(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint, CGPoint) -> Void = CGContext.addQuadCurve(to:control:)
    r.record("compiles", true)
}
