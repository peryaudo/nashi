// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecyclesceneDidBecomeActiveDelegate: NSObject, UIWindowSceneDelegate {
    func sceneDidBecomeActive(_ scene: UIScene) {}
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneDelegate_sceneDidBecomeActive(_ r: Recorder) {
    let _: any UISceneDelegate = SceneLifecyclesceneDidBecomeActiveDelegate()
    let _: (any UISceneDelegate, UIScene) -> Void = {
#if canImport(ObjectiveC)
        $0.sceneDidBecomeActive?($1)
#else
        $0.sceneDidBecomeActive($1)
#endif
    }
    r.record("compiled", true)
}
