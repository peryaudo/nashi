// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityFrame(_ r: Recorder) {
    let _: (NSObject) -> CGRect = { $0.accessibilityFrame }
    let _: (NSObject, CGRect) -> Void = { $0.accessibilityFrame = $1 }
    r.record("compiled", true)
}
