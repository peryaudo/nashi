// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneSession_scene(_ r: Recorder) {
    let _: (UISceneSession) -> UIScene? = { $0.scene }
    r.record("compiled", true)
}
