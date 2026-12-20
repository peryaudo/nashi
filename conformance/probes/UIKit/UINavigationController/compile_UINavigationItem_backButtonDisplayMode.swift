// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_backButtonDisplayMode(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationItem.BackButtonDisplayMode = { $0.backButtonDisplayMode }
    let _: (UINavigationItem, UINavigationItem.BackButtonDisplayMode) -> Void = { $0.backButtonDisplayMode = $1 }
    r.record("compiled", true)
}
