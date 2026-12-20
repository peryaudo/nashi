// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleAssignedDelegate: NSObject, UIWindowSceneDelegate {}

@MainActor
func probe_UIKit_SceneLifecycle_delegate_class_assignment(_ r: Recorder) {
    let config = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
    config.delegateClass = SceneLifecycleAssignedDelegate.self
    r.record("assigned", config.delegateClass == SceneLifecycleAssignedDelegate.self)
    config.delegateClass = nil
    r.record("cleared", config.delegateClass == nil)
}
