// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UITextField(_ r: Recorder) {
    let _: UIView.Type = UITextField.self
    r.record("compiled", true)
}
