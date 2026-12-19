// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRendererContext_clip(_ r: Recorder) {
    let call: (UIGraphicsRendererContext, CGRect) -> Void = { $0.clip(to: $1) }
    _ = call
    r.record("compiles", true)
}
