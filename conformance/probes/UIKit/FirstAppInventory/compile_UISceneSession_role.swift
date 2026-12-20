// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UISceneSession_role(_ r: Recorder) {
    let reference = { (value: UISceneSession) -> UISceneSession.Role in value.role }
    _ = reference
    r.record("compiles", true)
}
