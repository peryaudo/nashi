// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_State_background(_ r: Recorder) {
    let _: () -> UIApplication.State = { .background }
    r.record("compiled", true)
}
