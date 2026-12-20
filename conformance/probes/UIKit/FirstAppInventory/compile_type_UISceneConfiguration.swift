// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UISceneConfiguration(_ r: Recorder) {
    _ = UISceneConfiguration.self
    let reference = { (value: UISceneConfiguration) -> NSObject in value }
    _ = reference
    r.record("compiles", true)
}
