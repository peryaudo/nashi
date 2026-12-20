// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIOpenURLContext(_ r: Recorder) {
    _ = UIOpenURLContext.self
    let reference = { (value: UIOpenURLContext) -> NSObject in value }
    _ = reference
    r.record("compiles", true)
}
