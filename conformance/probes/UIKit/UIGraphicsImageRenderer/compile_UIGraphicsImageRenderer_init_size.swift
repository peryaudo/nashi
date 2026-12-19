// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_init_size(_ r: Recorder) {
    let call: (CGSize) -> UIGraphicsImageRenderer = { UIGraphicsImageRenderer(size: $0) }
    _ = call
    r.record("compiles", true)
}
