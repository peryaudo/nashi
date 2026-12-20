// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIKeyInput_deleteBackward(_ r: Recorder) {
    let _: (any UIKeyInput) -> Void = { $0.deleteBackward() }
    r.record("compiled", true)
}
