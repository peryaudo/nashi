// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityTraits(_ r: Recorder) {
    let _: (NSObject) -> UIAccessibilityTraits = { $0.accessibilityTraits }
    let _: (NSObject, UIAccessibilityTraits) -> Void = { $0.accessibilityTraits = $1 }
    r.record("compiled", true)
}
