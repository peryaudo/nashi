// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchMainDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplicationDelegate_main(_ r: Recorder) {
    let _: @MainActor () -> Void = AppLaunchMainDelegate.main
    r.record("compiled", true)
}
