// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UIWritingToolsBehavior(_ r: Recorder) {
    let _: UIWritingToolsBehavior.Type = UIWritingToolsBehavior.self
    r.record("compiled", true)
}
