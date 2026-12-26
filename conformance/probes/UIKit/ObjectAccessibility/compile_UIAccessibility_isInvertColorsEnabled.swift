// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_isInvertColorsEnabled(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.isInvertColorsEnabled }
    r.record("compiled", true)
}
