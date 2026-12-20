// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecyclesceneWillResignActiveDelegate: NSObject, UIWindowSceneDelegate {
    func sceneWillResignActive(_ scene: UIScene) {}
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneDelegate_sceneWillResignActive(_ r: Recorder) {
    let _: any UISceneDelegate = SceneLifecyclesceneWillResignActiveDelegate()
    let _: (any UISceneDelegate, UIScene) -> Void = {
#if canImport(ObjectiveC)
        $0.sceneWillResignActive?($1)
#else
        $0.sceneWillResignActive($1)
#endif
    }
    r.record("compiled", true)
}
