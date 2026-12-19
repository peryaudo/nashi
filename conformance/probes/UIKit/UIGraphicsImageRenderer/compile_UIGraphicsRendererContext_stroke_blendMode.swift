// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRendererContext_stroke_blendMode(_ r: Recorder) {
    let call: (UIGraphicsRendererContext, CGRect, CGBlendMode) -> Void = { $0.stroke($1, blendMode: $2) }
    _ = call
    r.record("compiles", true)
}
