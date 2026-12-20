// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIResponder_canBecomeFirstResponder(_ r: Recorder) {
    let _: (UIResponder) -> Bool = { $0.canBecomeFirstResponder }
    r.record("compiled", true)
}
