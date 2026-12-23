// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class EmptyApplicationDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_UIKit_UIApplication_delegate_without_life_cycle_methods(_ r: Recorder) {
    let delegate = EmptyApplicationDelegate()
    let selectors = ["applicationDidBecomeActive:", "applicationDidEnterBackground:", "applicationWillTerminate:"]
    r.record("responds", selectors.map { delegate.responds(to: NSSelectorFromString($0)) })
}
