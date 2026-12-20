// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneSession_configuration(_ r: Recorder) {
    let _: (UISceneSession) -> UISceneConfiguration = { $0.configuration }
    r.record("compiled", true)
}
