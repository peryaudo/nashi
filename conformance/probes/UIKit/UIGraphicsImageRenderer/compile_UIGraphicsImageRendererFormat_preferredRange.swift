// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_preferredRange(_ r: Recorder) {
    let call: (UIGraphicsImageRendererFormat, UIGraphicsImageRendererFormat.Range) -> UIGraphicsImageRendererFormat.Range = { value, newValue in value.preferredRange = newValue; return value.preferredRange }
    _ = call
    r.record("compiles", true)
}
