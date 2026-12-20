// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_writingToolsBehavior(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UIWritingToolsBehavior? = { $0.writingToolsBehavior }
    r.record("compiled", true)
}
