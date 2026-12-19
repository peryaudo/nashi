// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_init_size_format(_ r: Recorder) {
    let call: (CGSize, UIGraphicsImageRendererFormat) -> UIGraphicsImageRenderer = { UIGraphicsImageRenderer(size: $0, format: $1) }
    _ = call
    r.record("compiles", true)
}
