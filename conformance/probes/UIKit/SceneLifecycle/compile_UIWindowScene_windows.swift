// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindowScene_windows(_ r: Recorder) {
    let _: (UIWindowScene) -> [UIWindow] = { $0.windows }
    r.record("compiled", true)
}
