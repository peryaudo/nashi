// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGContext_drawShading(_ r: Recorder) {
    let _: (CGContext) -> (CGShading) -> Void = CGContext.drawShading
    r.record("compiles", true)
}
