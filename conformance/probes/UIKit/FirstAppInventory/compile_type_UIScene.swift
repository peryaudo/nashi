// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIScene(_ r: Recorder) {
    _ = UIScene.self
    let reference = { (value: UIScene) -> UIResponder in value }
    _ = reference
    r.record("compiles", true)
}
