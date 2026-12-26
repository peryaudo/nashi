// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_isAccessibilityElement(_ r: Recorder) {
    let _: (NSObject) -> Bool = { $0.isAccessibilityElement }
    let _: (NSObject, Bool) -> Void = { $0.isAccessibilityElement = $1 }
    r.record("compiled", true)
}
