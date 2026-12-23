// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplicationDelegate_members(_ r: Recorder) {
    let _: (any UIApplicationDelegate, UIApplication, Set<UISceneSession>) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didDiscardSceneSessions: x0)
#else
        d.application(a, didDiscardSceneSessions: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationDidEnterBackground?(a)
#else
        d.applicationDidEnterBackground(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationWillTerminate?(a)
#else
        d.applicationWillTerminate(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationProtectedDataDidBecomeAvailable?(a)
#else
        d.applicationProtectedDataDidBecomeAvailable(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationProtectedDataWillBecomeUnavailable?(a)
#else
        d.applicationProtectedDataWillBecomeUnavailable(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationDidReceiveMemoryWarning?(a)
#else
        d.applicationDidReceiveMemoryWarning(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationSignificantTimeChange?(a)
#else
        d.applicationSignificantTimeChange(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationShouldRequestHealthAuthorization?(a)
#else
        d.applicationShouldRequestHealthAuthorization(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationDidFinishLaunching?(a)
#else
        d.applicationDidFinishLaunching(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationWillResignActive?(a)
#else
        d.applicationWillResignActive(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Void? = { d, a in
#if canImport(ObjectiveC)
        d.applicationWillEnterForeground?(a)
#else
        d.applicationWillEnterForeground(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIApplication.ExtensionPointIdentifier) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, shouldAllowExtensionPointIdentifier: x0)
#else
        d.application(a, shouldAllowExtensionPointIdentifier: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication) -> Bool? = { d, a in
#if canImport(ObjectiveC)
        d.applicationShouldAutomaticallyLocalizeKeyCommands?(a)
#else
        d.applicationShouldAutomaticallyLocalizeKeyCommands(a)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, CGRect) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, willChangeStatusBarFrame: x0)
#else
        d.application(a, willChangeStatusBarFrame: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, CGRect) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didChangeStatusBarFrame: x0)
#else
        d.application(a, didChangeStatusBarFrame: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSUserActivity) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didUpdate: x0)
#else
        d.application(a, didUpdate: x0)
#endif
    }
    r.record("compiled", true)
}
