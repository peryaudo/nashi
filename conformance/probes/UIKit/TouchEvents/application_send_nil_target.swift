// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_application_send_nil_target(_ r: Recorder) {
    r.record("handled", UIApplication.shared.sendAction(NSSelectorFromString("nashiTouchMissingAction"), to: nil, from: nil, for: nil))
}
