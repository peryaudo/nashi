// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UISceneSession(_ r: Recorder) {
    _ = UISceneSession.self
    let reference = { (value: UISceneSession) -> NSObject in value }
    _ = reference
    r.record("compiles", true)
}
