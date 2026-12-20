// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_conformances_UITextField(_ r: Recorder) {
    func require<T: UIKeyInput & UITextInputTraits>(_: T.Type) {}
    require(UITextField.self)
    r.record("compiled", true)
}
