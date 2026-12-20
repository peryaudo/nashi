// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecyclesceneWillEnterForegroundDelegate: NSObject, UIWindowSceneDelegate {
    func sceneWillEnterForeground(_ scene: UIScene) {}
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneDelegate_sceneWillEnterForeground(_ r: Recorder) {
    let _: any UISceneDelegate = SceneLifecyclesceneWillEnterForegroundDelegate()
    let _: (any UISceneDelegate, UIScene) -> Void = {
#if canImport(ObjectiveC)
        $0.sceneWillEnterForeground?($1)
#else
        $0.sceneWillEnterForeground($1)
#endif
    }
    r.record("compiled", true)
}
