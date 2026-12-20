// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindow_init_windowScene(_ r: Recorder) {
    let _: (UIWindowScene) -> UIWindow = { UIWindow(windowScene: $0) }
    r.record("compiled", true)
}
