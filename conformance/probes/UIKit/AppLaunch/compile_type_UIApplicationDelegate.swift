// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchEmptyDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_UIKit_AppLaunch_compile_type_UIApplicationDelegate(_ r: Recorder) {
    let _: any UIApplicationDelegate = AppLaunchEmptyDelegate()
    r.record("compiled", true)
}
