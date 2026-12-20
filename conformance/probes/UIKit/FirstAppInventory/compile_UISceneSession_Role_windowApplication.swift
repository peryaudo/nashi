// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UISceneSession_Role_windowApplication(_ r: Recorder) {
    let reference = { () -> UISceneSession.Role in UISceneSession.Role.windowApplication }
    _ = reference
    r.record("compiles", true)
}
