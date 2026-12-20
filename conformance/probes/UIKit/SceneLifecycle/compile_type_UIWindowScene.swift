// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_type_UIWindowScene(_ r: Recorder) {
    let _: UIScene.Type = UIWindowScene.self
    r.record("compiled", true)
}
