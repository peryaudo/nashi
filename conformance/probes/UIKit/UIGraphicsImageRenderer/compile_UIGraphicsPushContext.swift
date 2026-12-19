// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsPushContext(_ r: Recorder) {
    let call: (CGContext) -> Void = UIGraphicsPushContext
    _ = call
    r.record("compiles", true)
}
