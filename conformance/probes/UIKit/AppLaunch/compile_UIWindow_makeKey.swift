// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIWindow_makeKey(_ r: Recorder) {
    let _: (UIWindow) -> Void = { $0.makeKey() }
    r.record("compiled", true)
}
