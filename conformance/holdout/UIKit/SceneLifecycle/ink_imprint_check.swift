// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_ink_imprint_check(_ r: Recorder) {
    let roles = [UISceneSession.Role(rawValue: "desk"), UISceneSession.Role(rawValue: "desk"),
                 UISceneSession.Role(rawValue: "lamp"), UISceneSession.Role(rawValue: "")]
    r.record("raw", roles.map { $0.rawValue })
    r.record("equal", roles.map { $0 == roles[0] })
    r.record("distinct", Set(roles).count)
}
