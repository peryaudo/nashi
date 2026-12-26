// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_isSpeakSelectionEnabled(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.isSpeakSelectionEnabled }
    r.record("compiled", true)
}
