// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRendererContext_cgContext(_ r: Recorder) {
    let call: (UIGraphicsRendererContext) -> CGContext = { $0.cgContext }
    _ = call
    r.record("compiles", true)
}
