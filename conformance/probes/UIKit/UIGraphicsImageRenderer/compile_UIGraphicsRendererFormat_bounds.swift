// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRendererFormat_bounds(_ r: Recorder) {
    let call: (UIGraphicsRendererFormat) -> CGRect = { $0.bounds }
    _ = call
    r.record("compiles", true)
}
