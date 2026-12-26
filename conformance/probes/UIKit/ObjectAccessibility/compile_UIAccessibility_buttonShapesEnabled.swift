// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_buttonShapesEnabled(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.buttonShapesEnabled }
    r.record("compiled", true)
}
