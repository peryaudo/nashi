// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextField_delegate(_ r: Recorder) {
    let _: (UITextField) -> (any UITextFieldDelegate)? = { $0.delegate }
    let _: (UITextField, (any UITextFieldDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
