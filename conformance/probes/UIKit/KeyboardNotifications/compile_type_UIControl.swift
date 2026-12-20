// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UIControl(_ r: Recorder) {
    let _: UIView.Type = UIControl.self
    r.record("compiled", true)
}
