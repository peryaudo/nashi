// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBarAppearance_init(_ r: Recorder) {
    let _: () -> UINavigationBarAppearance = { UINavigationBarAppearance() }
    r.record("compiled", true)
}
