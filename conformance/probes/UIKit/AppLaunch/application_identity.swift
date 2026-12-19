// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_application_identity(_ r: Recorder) {
    let app = UIApplication.shared
    r.record("sameShared", app === UIApplication.shared)
    r.record("hasDelegate", app.delegate != nil)
    r.record("objectiveCClass", NSStringFromClass(type(of: app)))
}
