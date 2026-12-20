// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextSmartQuotesType_no(_ r: Recorder) {
    let _: () -> UITextSmartQuotesType = { .no }
    r.record("compiled", true)
}
