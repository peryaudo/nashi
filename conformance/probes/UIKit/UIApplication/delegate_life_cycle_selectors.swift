// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class LifeCycleDelegate: NSObject, UIApplicationDelegate {
    func applicationDidBecomeActive(_ application: UIApplication) {}
    func applicationWillResignActive(_ application: UIApplication) {}
    func applicationDidEnterBackground(_ application: UIApplication) {}
    func applicationWillEnterForeground(_ application: UIApplication) {}
    func applicationWillTerminate(_ application: UIApplication) {}
    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {}
    func applicationSignificantTimeChange(_ application: UIApplication) {}
}

@MainActor
func probe_UIKit_UIApplication_delegate_life_cycle_selectors(_ r: Recorder) {
    let delegate = LifeCycleDelegate()
    let selectors = ["applicationDidBecomeActive:", "applicationWillResignActive:", "applicationDidEnterBackground:",
                     "applicationWillEnterForeground:", "applicationWillTerminate:", "applicationDidReceiveMemoryWarning:",
                     "applicationSignificantTimeChange:"]
    r.record("responds", selectors.map { delegate.responds(to: NSSelectorFromString($0)) })
}
