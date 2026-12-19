// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_DrawingActions(_ r: Recorder) {
    let _: UIGraphicsImageRenderer.DrawingActions = { _ in }
    r.record("compiles", true)
}
