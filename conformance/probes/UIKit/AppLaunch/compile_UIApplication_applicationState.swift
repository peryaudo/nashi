// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_applicationState(_ r: Recorder) {
    let _: (UIApplication) -> UIApplication.State = { $0.applicationState }
    r.record("compiled", true)
}
