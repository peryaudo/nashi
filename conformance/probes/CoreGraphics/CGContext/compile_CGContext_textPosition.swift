// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_textPosition(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<CGContext, CGPoint> = \CGContext.textPosition
    r.record("compiles", true)
}
