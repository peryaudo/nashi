// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_additionalOverflowItems(_ r: Recorder) {
    let _: (UINavigationItem) -> UIDeferredMenuElement? = { $0.additionalOverflowItems }
    let _: (UINavigationItem, UIDeferredMenuElement?) -> Void = { $0.additionalOverflowItems = $1 }
    r.record("compiled", true)
}
