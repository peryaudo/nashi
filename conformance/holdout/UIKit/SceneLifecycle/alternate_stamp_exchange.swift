// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleAlternateDelegate: UIResponder, UIWindowSceneDelegate {}

@MainActor
func probe_UIKit_SceneLifecycle_alternate_stamp_exchange(_ r: Recorder) {
    let config = UISceneConfiguration(name: "variant", sessionRole: .windowApplication)
    config.delegateClass = SceneLifecycleAlternateDelegate.self
    r.record("assigned", config.delegateClass == SceneLifecycleAlternateDelegate.self)
    config.delegateClass = nil
    r.record("cleared", config.delegateClass == nil)
}
