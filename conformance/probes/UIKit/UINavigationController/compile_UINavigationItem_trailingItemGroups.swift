// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_trailingItemGroups(_ r: Recorder) {
    let _: (UINavigationItem) -> [UIBarButtonItemGroup] = { $0.trailingItemGroups }
    let _: (UINavigationItem, [UIBarButtonItemGroup]) -> Void = { $0.trailingItemGroups = $1 }
    r.record("compiled", true)
}
