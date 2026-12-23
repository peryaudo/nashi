// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplicationDelegate_other(_ r: Recorder) {
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, shouldSaveSecureApplicationState: x0)
#else
        d.application(a, shouldSaveSecureApplicationState: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, shouldRestoreSecureApplicationState: x0)
#else
        d.application(a, shouldRestoreSecureApplicationState: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, [String], NSCoder) -> UIViewController?? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, viewControllerWithRestorationIdentifierPath: x0, coder: x1)
#else
        d.application(a, viewControllerWithRestorationIdentifierPath: x0, coder: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, willEncodeRestorableStateWith: x0)
#else
        d.application(a, willEncodeRestorableStateWith: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didDecodeRestorableStateWith: x0)
#else
        d.application(a, didDecodeRestorableStateWith: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String, @escaping () -> Void) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, handleEventsForBackgroundURLSession: x0, completionHandler: x1)
#else
        d.application(a, handleEventsForBackgroundURLSession: x0, completionHandler: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, Data) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didRegisterForRemoteNotificationsWithDeviceToken: x0)
#else
        d.application(a, didRegisterForRemoteNotificationsWithDeviceToken: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, any Error) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didFailToRegisterForRemoteNotificationsWithError: x0)
#else
        d.application(a, didFailToRegisterForRemoteNotificationsWithError: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, [AnyHashable: Any]?, @escaping ([AnyHashable: Any]?) -> Void) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, handleWatchKitExtensionRequest: x0, reply: x1)
#else
        d.application(a, handleWatchKitExtensionRequest: x0, reply: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, [AnyHashable: Any]) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didReceiveRemoteNotification: x0)
#else
        d.application(a, didReceiveRemoteNotification: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String?, [AnyHashable: Any], @escaping () -> Void) -> Void? = { d, a, x0, x1, x2 in
#if canImport(ObjectiveC)
        d.application?(a, handleActionWithIdentifier: x0, forRemoteNotification: x1, completionHandler: x2)
#else
        d.application(a, handleActionWithIdentifier: x0, forRemoteNotification: x1, completionHandler: x2)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String?, [AnyHashable: Any], [AnyHashable: Any], @escaping () -> Void) -> Void? = { d, a, x0, x1, x2, x3 in
#if canImport(ObjectiveC)
        d.application?(a, handleActionWithIdentifier: x0, forRemoteNotification: x1, withResponseInfo: x2, completionHandler: x3)
#else
        d.application(a, handleActionWithIdentifier: x0, forRemoteNotification: x1, withResponseInfo: x2, completionHandler: x3)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, URL) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, handleOpen: x0)
#else
        d.application(a, handleOpen: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, URL, String?, Any) -> Bool? = { d, a, x0, x1, x2 in
#if canImport(ObjectiveC)
        d.application?(a, open: x0, sourceApplication: x1, annotation: x2)
#else
        d.application(a, open: x0, sourceApplication: x1, annotation: x2)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, shouldSaveApplicationState: x0)
#else
        d.application(a, shouldSaveApplicationState: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSCoder) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, shouldRestoreApplicationState: x0)
#else
        d.application(a, shouldRestoreApplicationState: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String) -> Bool? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, willContinueUserActivityWithType: x0)
#else
        d.application(a, willContinueUserActivityWithType: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String, any Error) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, didFailToContinueUserActivityWithType: x0, error: x1)
#else
        d.application(a, didFailToContinueUserActivityWithType: x0, error: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, URL, [UIApplication.OpenURLOptionsKey: Any]) -> Bool? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, open: x0, options: x1)
#else
        d.application(a, open: x0, options: x1)
#endif
    }
    r.record("compiled", true)
}
