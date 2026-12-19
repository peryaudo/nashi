// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_compile_CGContext_clip_to_mask(_ r: Recorder) {
    let _: (CGContext) -> (CGRect, CGImage) -> Void = CGContext.clip(to:mask:)
    r.record("compiles", true)
}
