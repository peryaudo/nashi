// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_isVoiceOverRunning(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.isVoiceOverRunning }
    r.record("compiled", true)
}
