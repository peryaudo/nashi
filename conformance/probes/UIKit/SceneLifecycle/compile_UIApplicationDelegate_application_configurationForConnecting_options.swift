// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleConfiguringDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: nil, sessionRole: session.role)
    }
}

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIApplicationDelegate_application_configurationForConnecting_options(_ r: Recorder) {
    let _: any UIApplicationDelegate = SceneLifecycleConfiguringDelegate()
    let _: (any UIApplicationDelegate, UIApplication, UISceneSession, UIScene.ConnectionOptions) -> UISceneConfiguration? = {
#if canImport(ObjectiveC)
        $0.application?($1, configurationForConnecting: $2, options: $3)
#else
        $0.application($1, configurationForConnecting: $2, options: $3)
#endif
    }
    r.record("compiled", true)
}
