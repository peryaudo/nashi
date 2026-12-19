// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_opaque(_ r: Recorder) {
    let call: (UIGraphicsImageRendererFormat, Bool) -> Bool = { value, newValue in value.opaque = newValue; return value.opaque }
    _ = call
    r.record("compiles", true)
}
