// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_smartQuotesType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextSmartQuotesType? = { $0.smartQuotesType }
    r.record("compiled", true)
}
