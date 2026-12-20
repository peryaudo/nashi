// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextView_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UITextView? = { UITextView(coder: $0) }
    r.record("compiled", true)
}
