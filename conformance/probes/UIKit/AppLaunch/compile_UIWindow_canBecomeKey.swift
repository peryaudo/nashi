// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIWindow_canBecomeKey(_ r: Recorder) {
    let _: (UIWindow) -> Bool = { $0.canBecomeKey }
    r.record("compiled", true)
}
