// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UINavigationBarAppearance(_ r: Recorder) {
    let _: UINavigationBarAppearance.Type = UINavigationBarAppearance.self
    r.record("compiled", true)
}
