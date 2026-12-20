// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_compactAppearance(_ r: Recorder) {
    let _: (UINavigationBar) -> UINavigationBarAppearance? = { $0.compactAppearance }
    let _: (UINavigationBar, UINavigationBarAppearance?) -> Void = { $0.compactAppearance = $1 }
    r.record("compiled", true)
}
