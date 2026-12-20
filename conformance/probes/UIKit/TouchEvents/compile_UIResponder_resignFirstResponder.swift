// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIResponder_resignFirstResponder(_ r: Recorder) {
    let _: (UIResponder) -> Bool = { $0.resignFirstResponder() }
    r.record("compiled", true)
}
