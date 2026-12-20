// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_violets_along_trail(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardIsLocalUserInfoKey)
    r.record("UILabel", UILabel.keyboardIsLocalUserInfoKey)
    r.record("UITextField", UITextField.keyboardIsLocalUserInfoKey)
}
