// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_prepare(_ r: Recorder) {
    let call: (CGContext, UIGraphicsRendererContext) -> Void = { UIGraphicsRenderer.prepare($0, with: $1) }
    _ = call
    r.record("compiles", true)
}
