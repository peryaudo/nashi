// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleWindowDelegate: NSObject, UIWindowSceneDelegate {
    var window: UIWindow?
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindowSceneDelegate_window(_ r: Recorder) {
    let _: any UIWindowSceneDelegate = SceneLifecycleWindowDelegate()
    let _: (any UIWindowSceneDelegate) -> UIWindow? = { object in
#if canImport(ObjectiveC)
        return object.window ?? nil
#else
        return object.window
#endif
    }
    let _: (SceneLifecycleWindowDelegate, UIWindow?) -> Void = { $0.window = $1 }
    r.record("compiled", true)
}
