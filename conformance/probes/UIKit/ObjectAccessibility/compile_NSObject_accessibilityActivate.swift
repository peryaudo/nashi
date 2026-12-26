// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_NSObject_accessibilityActivate(_ r: Recorder) {
    let _: (NSObject) -> Bool = { $0.accessibilityActivate() }
    r.record("compiled", true)
}
