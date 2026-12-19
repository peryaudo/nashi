// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchIdentityDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_UIKit_AppLaunch_application_identity(_ r: Recorder) {
    let app = UIApplication.shared
    let original = app.delegate
    let delegate = AppLaunchIdentityDelegate()
    defer { app.delegate = original }
    app.delegate = delegate
    r.record("sameShared", app === UIApplication.shared)
    r.record("hasDelegate", app.delegate != nil)
    r.record("sameDelegate", UIApplication.shared.delegate === delegate)
    r.record("objectiveCClass", NSStringFromClass(type(of: app)))
}
