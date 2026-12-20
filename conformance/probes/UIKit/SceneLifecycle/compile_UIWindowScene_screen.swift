// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindowScene_screen(_ r: Recorder) {
    let _: (UIWindowScene) -> UIScreen = { $0.screen }
    r.record("compiled", true)
}
