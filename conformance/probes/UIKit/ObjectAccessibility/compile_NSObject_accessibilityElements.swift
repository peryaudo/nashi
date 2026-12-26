// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityElements(_ r: Recorder) {
    let _: (NSObject) -> [Any]? = { $0.accessibilityElements }
    let _: (NSObject, [Any]?) -> Void = { $0.accessibilityElements = $1 }
    r.record("compiled", true)
}
