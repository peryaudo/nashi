// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextFieldDelegate_textFieldDidBeginEditing(_ r: Recorder) {
    let _: (any UITextFieldDelegate, UITextField) -> Void = { $0.textFieldDidBeginEditing?($1) }
    r.record("compiled", true)
}
