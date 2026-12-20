// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_backAction(_ r: Recorder) {
    let _: (UINavigationItem) -> UIAction? = { $0.backAction }
    let _: (UINavigationItem, UIAction?) -> Void = { $0.backAction = $1 }
    r.record("compiled", true)
}
