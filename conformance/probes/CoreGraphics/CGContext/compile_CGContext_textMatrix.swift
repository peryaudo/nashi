// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_textMatrix(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<CGContext, CGAffineTransform> = \CGContext.textMatrix
    r.record("compiles", true)
}
