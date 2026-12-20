// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIKeyInput_insertText(_ r: Recorder) {
    let _: (any UIKeyInput, String) -> Void = { $0.insertText($1) }
    r.record("compiled", true)
}
