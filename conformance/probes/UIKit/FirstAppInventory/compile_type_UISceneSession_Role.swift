// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UISceneSession_Role(_ r: Recorder) {
    _ = UISceneSession.Role.self
    r.record("compiles", true)
}
