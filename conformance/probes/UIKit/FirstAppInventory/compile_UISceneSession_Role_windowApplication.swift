// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UISceneSession_Role_windowApplication(_ r: Recorder) {
    let _: UISceneSession.Role = UISceneSession.Role.windowApplication
    r.record("compiles", true)
}
