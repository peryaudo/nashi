// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_application_send_missing_action(_ r: Recorder) {
    let target = NSObject()
    r.record("handled", UIApplication.shared.sendAction(NSSelectorFromString("nashiTouchMissingAction"), to: target, from: nil, for: nil))
}
