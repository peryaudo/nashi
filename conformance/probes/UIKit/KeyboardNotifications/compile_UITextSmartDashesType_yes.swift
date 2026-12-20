// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextSmartDashesType_yes(_ r: Recorder) {
    let _: () -> UITextSmartDashesType = { .yes }
    r.record("compiled", true)
}
