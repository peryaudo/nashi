// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_shouldDifferentiateWithoutColor(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.shouldDifferentiateWithoutColor }
    r.record("compiled", true)
}
