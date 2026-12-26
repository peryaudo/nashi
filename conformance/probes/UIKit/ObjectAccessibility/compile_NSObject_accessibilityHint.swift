// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityHint(_ r: Recorder) {
    let _: (NSObject) -> String? = { $0.accessibilityHint }
    let _: (NSObject, String?) -> Void = { $0.accessibilityHint = $1 }
    r.record("compiled", true)
}
