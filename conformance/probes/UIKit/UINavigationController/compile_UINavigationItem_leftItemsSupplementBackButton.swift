// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_leftItemsSupplementBackButton(_ r: Recorder) {
    let _: (UINavigationItem) -> Bool = { $0.leftItemsSupplementBackButton }
    let _: (UINavigationItem, Bool) -> Void = { $0.leftItemsSupplementBackButton = $1 }
    r.record("compiled", true)
}
