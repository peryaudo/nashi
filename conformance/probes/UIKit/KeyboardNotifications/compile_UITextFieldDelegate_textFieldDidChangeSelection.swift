// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextFieldDelegate_textFieldDidChangeSelection(_ r: Recorder) {
    let _: (any UITextFieldDelegate, UITextField) -> Void = { $0.textFieldDidChangeSelection?($1) }
    r.record("compiled", true)
}
