// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextAutocapitalizationType_words(_ r: Recorder) {
    let _: () -> UITextAutocapitalizationType = { .words }
    r.record("compiled", true)
}
