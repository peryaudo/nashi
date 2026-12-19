// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_pathContains_mode(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint, CGPathDrawingMode) -> Bool = CGContext.pathContains(_:mode:)
    r.record("compiles", true)
}
