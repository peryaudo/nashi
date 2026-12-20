// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UISceneConfiguration_init_name_sessionRole(_ r: Recorder) {
    let reference = { (name: String?, role: UISceneSession.Role) -> UISceneConfiguration in UISceneConfiguration(name: name, sessionRole: role) }
    _ = reference
    r.record("compiles", true)
}
