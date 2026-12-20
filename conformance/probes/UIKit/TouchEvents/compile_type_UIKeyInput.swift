// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIKeyInput(_ r: Recorder) {
    let _: (any UIKeyInput).Type = (any UIKeyInput).self
    r.record("compiled", true)
}
