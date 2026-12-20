// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_init_session_connectionOptions(_ r: Recorder) {
    let _: (UISceneSession, UIScene.ConnectionOptions) -> UIScene = { UIScene(session: $0, connectionOptions: $1) }
    r.record("compiled", true)
}
