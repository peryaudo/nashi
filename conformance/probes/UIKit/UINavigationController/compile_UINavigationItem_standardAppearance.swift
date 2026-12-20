// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_standardAppearance(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationBarAppearance? = { $0.standardAppearance }
    let _: (UINavigationItem, UINavigationBarAppearance?) -> Void = { $0.standardAppearance = $1 }
    r.record("compiled", true)
}
