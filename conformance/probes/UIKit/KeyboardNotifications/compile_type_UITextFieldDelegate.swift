// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextFieldDelegate(_ r: Recorder) {
    let _: (any UITextFieldDelegate).Type = (any UITextFieldDelegate).self
    r.record("compiled", true)
}
