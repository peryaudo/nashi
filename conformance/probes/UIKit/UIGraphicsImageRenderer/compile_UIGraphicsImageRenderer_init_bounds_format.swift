// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_init_bounds_format(_ r: Recorder) {
    let call: (CGRect, UIGraphicsImageRendererFormat) -> UIGraphicsImageRenderer = { UIGraphicsImageRenderer(bounds: $0, format: $1) }
    _ = call
    r.record("compiles", true)
}
