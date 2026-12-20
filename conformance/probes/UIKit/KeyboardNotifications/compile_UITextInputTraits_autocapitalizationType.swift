// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_autocapitalizationType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextAutocapitalizationType? = { $0.autocapitalizationType }
    r.record("compiled", true)
}
