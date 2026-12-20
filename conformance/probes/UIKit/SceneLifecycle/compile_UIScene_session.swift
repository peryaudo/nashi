// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_session(_ r: Recorder) {
    let _: (UIScene) -> UISceneSession = { $0.session }
    r.record("compiled", true)
}
