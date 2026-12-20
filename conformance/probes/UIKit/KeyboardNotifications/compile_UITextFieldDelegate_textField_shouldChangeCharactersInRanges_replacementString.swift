// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextFieldDelegate_textField_shouldChangeCharactersInRanges_replacementString(_ r: Recorder) {
    let _: (any UITextFieldDelegate, UITextField, [NSValue], String) -> Bool? = { $0.textField?($1, shouldChangeCharactersInRanges: $2, replacementString: $3) }
    r.record("compiled", true)
}
