// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_context(_ r: Recorder) {
    let call: (UIGraphicsRendererFormat) -> CGContext? = { UIGraphicsRenderer.context(with: $0) }
    _ = call
    r.record("compiles", true)
}
