// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIView_index_ofAccessibilityElement(_ r: Recorder) {
    let _: (UIView, Any) -> Int = { $0.index(ofAccessibilityElement: $1) }
    r.record("compiled", true)
}
