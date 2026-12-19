// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_shared(_ r: Recorder) {
    let _: () -> UIApplication = { UIApplication.shared }
    r.record("compiled", true)
}
