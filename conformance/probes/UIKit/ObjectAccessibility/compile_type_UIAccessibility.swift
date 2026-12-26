// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_type_UIAccessibility(_ r: Recorder) {
    let _: UIAccessibility.Type = UIAccessibility.self
    r.record("compiled", true)
}
