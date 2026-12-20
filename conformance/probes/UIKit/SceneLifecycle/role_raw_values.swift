// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_role_raw_values(_ r: Recorder) {
    let canonical = UISceneSession.Role.windowApplication
    let roles = [canonical, UISceneSession.Role(rawValue: canonical.rawValue),
                 UISceneSession.Role(rawValue: "other"), UISceneSession.Role(rawValue: "")]
    r.record("raw", roles.map { $0.rawValue })
    r.record("equal", roles.map { $0 == canonical })
    r.record("distinct", Set(roles).count)
}
