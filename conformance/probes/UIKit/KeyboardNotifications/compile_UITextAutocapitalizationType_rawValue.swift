// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextAutocapitalizationType_rawValue(_ r: Recorder) {
    let _: (UITextAutocapitalizationType) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
