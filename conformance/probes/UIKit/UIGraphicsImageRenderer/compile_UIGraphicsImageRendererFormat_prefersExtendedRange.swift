// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_prefersExtendedRange(_ r: Recorder) {
    let call: (UIGraphicsImageRendererFormat, Bool) -> Bool = { value, newValue in value.prefersExtendedRange = newValue; return value.prefersExtendedRange }
    _ = call
    r.record("compiles", true)
}
