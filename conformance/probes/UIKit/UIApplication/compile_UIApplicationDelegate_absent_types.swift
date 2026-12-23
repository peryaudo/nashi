// SPDX-License-Identifier: Apache-2.0
import Foundation
import CloudKit
import Intents
import UIKit
import ProbeKit

// Calling an async requirement that returns a value crashes the Swift 6.2 compiler, so these forms
// are checked by conformance: #selector accepts a method only when it matches a requirement.
private final class AsyncAbsentTypesDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) async -> UIBackgroundFetchResult { .noData }
    func application(_ application: UIApplication, handleWatchKitExtensionRequest userInfo: [AnyHashable: Any]?) async -> [AnyHashable: Any]? { nil }
    func application(_ application: UIApplication, handle intent: INIntent) async -> INIntentResponse { INIntentResponse() }
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool { false }
}

@MainActor
func probe_UIKit_UIApplication_compile_UIApplicationDelegate_absent_types(_ r: Recorder) {
    let _: (any UIApplicationDelegate, UIApplication, String) async -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        await d.application?(a, handleEventsForBackgroundURLSession: x0)
#else
        await d.application(a, handleEventsForBackgroundURLSession: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, [AnyHashable: Any], @escaping (UIBackgroundFetchResult) -> Void) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, didReceiveRemoteNotification: x0, fetchCompletionHandler: x1)
#else
        d.application(a, didReceiveRemoteNotification: x0, fetchCompletionHandler: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, INIntent) -> Any?? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, handlerFor: x0)
#else
        d.application(a, handlerFor: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIUserNotificationSettings) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didRegister: x0)
#else
        d.application(a, didRegister: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UILocalNotification) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didReceive: x0)
#else
        d.application(a, didReceive: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String?, UILocalNotification, @escaping () -> Void) -> Void? = { d, a, x0, x1, x2 in
#if canImport(ObjectiveC)
        d.application?(a, handleActionWithIdentifier: x0, for: x1, completionHandler: x2)
#else
        d.application(a, handleActionWithIdentifier: x0, for: x1, completionHandler: x2)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, String?, UILocalNotification, [AnyHashable: Any], @escaping () -> Void) -> Void? = { d, a, x0, x1, x2, x3 in
#if canImport(ObjectiveC)
        d.application?(a, handleActionWithIdentifier: x0, for: x1, withResponseInfo: x2, completionHandler: x3)
#else
        d.application(a, handleActionWithIdentifier: x0, for: x1, withResponseInfo: x2, completionHandler: x3)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIInterfaceOrientation, TimeInterval) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, willChangeStatusBarOrientation: x0, duration: x1)
#else
        d.application(a, willChangeStatusBarOrientation: x0, duration: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIInterfaceOrientation) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, didChangeStatusBarOrientation: x0)
#else
        d.application(a, didChangeStatusBarOrientation: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, INIntent, @escaping (INIntentResponse) -> Void) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, handle: x0, completionHandler: x1)
#else
        d.application(a, handle: x0, completionHandler: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, @escaping (UIBackgroundFetchResult) -> Void) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, performFetchWithCompletionHandler: x0)
#else
        d.application(a, performFetchWithCompletionHandler: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, NSUserActivity, @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, continue: x0, restorationHandler: x1)
#else
        d.application(a, continue: x0, restorationHandler: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIApplicationShortcutItem, @escaping (Bool) -> Void) -> Void? = { d, a, x0, x1 in
#if canImport(ObjectiveC)
        d.application?(a, performActionFor: x0, completionHandler: x1)
#else
        d.application(a, performActionFor: x0, completionHandler: x1)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, CKShare.Metadata) -> Void? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, userDidAcceptCloudKitShareWith: x0)
#else
        d.application(a, userDidAcceptCloudKitShareWith: x0)
#endif
    }
    let _: (any UIApplicationDelegate, UIApplication, UIWindow?) -> UIInterfaceOrientationMask? = { d, a, x0 in
#if canImport(ObjectiveC)
        d.application?(a, supportedInterfaceOrientationsFor: x0)
#else
        d.application(a, supportedInterfaceOrientationsFor: x0)
#endif
    }
    let _: Selector = #selector(AsyncAbsentTypesDelegate.application(_:didReceiveRemoteNotification:))
    let _: Selector = #selector(AsyncAbsentTypesDelegate.application(_:handleWatchKitExtensionRequest:))
    let _: Selector = #selector(AsyncAbsentTypesDelegate.application(_:handle:))
    let _: Selector = #selector(AsyncAbsentTypesDelegate.application(_:performActionFor:))
    r.record("compiled", true)
}
