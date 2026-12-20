// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIKeyInput_hasText(_ r: Recorder) {
    let _: (any UIKeyInput) -> Bool = { $0.hasText }
    r.record("compiled", true)
}
