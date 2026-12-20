// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_standardAppearance(_ r: Recorder) {
    let _: (UINavigationBar) -> UINavigationBarAppearance = { $0.standardAppearance }
    let _: (UINavigationBar, UINavigationBarAppearance) -> Void = { $0.standardAppearance = $1 }
    r.record("compiled", true)
}
