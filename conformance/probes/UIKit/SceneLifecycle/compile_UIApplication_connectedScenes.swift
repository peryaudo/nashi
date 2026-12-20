// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIApplication_connectedScenes(_ r: Recorder) {
    let _: (UIApplication) -> Set<UIScene> = { $0.connectedScenes }
    r.record("compiled", true)
}
