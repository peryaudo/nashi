// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_scale(_ r: Recorder) {
    let call: (UIGraphicsImageRendererFormat, CGFloat) -> CGFloat = { value, newValue in value.scale = newValue; return value.scale }
    _ = call
    r.record("compiles", true)
}
