// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_compactAppearance(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationBarAppearance? = { $0.compactAppearance }
    let _: (UINavigationItem, UINavigationBarAppearance?) -> Void = { $0.compactAppearance = $1 }
    r.record("compiled", true)
}
