// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIScene_ConnectionOptions(_ r: Recorder) {
    _ = UIScene.ConnectionOptions.self
    let reference = { (value: UIScene.ConnectionOptions) -> NSObject in value }
    _ = reference
    r.record("compiles", true)
}
