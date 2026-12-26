// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityValue(_ r: Recorder) {
    let _: (NSObject) -> String? = { $0.accessibilityValue }
    let _: (NSObject, String?) -> Void = { $0.accessibilityValue = $1 }
    r.record("compiled", true)
}
