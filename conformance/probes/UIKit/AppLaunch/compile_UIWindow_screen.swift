// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIWindow_screen(_ r: Recorder) {
    let _: (UIWindow) -> UIScreen = { $0.screen }
    let _: (UIWindow, UIScreen) -> Void = { $0.screen = $1 }
    r.record("compiled", true)
}
