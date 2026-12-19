// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_init_bounds(_ r: Recorder) {
    let call: (CGRect) -> UIGraphicsRenderer = { UIGraphicsRenderer(bounds: $0) }
    _ = call
    r.record("compiles", true)
}
