// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UINavigationController(_ r: Recorder) {
    let _: UINavigationController.Type = UINavigationController.self
    r.record("compiled", true)
}
