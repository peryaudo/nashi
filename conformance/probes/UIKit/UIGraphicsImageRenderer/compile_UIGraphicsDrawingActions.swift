// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsDrawingActions(_ r: Recorder) {
    let _: UIGraphicsDrawingActions = { _ in }
    r.record("compiles", true)
}
