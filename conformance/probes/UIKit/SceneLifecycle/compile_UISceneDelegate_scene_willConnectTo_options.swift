// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecyclescenewillConnectTooptionsDelegate: NSObject, UIWindowSceneDelegate {
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {}
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneDelegate_scene_willConnectTo_options(_ r: Recorder) {
    let _: any UISceneDelegate = SceneLifecyclescenewillConnectTooptionsDelegate()
    let _: (any UISceneDelegate, UIScene, UISceneSession, UIScene.ConnectionOptions) -> Void = {
#if canImport(ObjectiveC)
        $0.scene?($1, willConnectTo: $2, options: $3)
#else
        $0.scene($1, willConnectTo: $2, options: $3)
#endif
    }
    r.record("compiled", true)
}
