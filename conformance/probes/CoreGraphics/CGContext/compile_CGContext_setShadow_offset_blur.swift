// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setShadow_offset_blur(_ r: Recorder) {
    let _: (CGContext) -> (CGSize, CGFloat) -> Void = CGContext.setShadow(offset:blur:)
    r.record("compiles", true)
}
