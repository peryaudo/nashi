// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_centerItemGroups(_ r: Recorder) {
    let _: (UINavigationItem) -> [UIBarButtonItemGroup] = { $0.centerItemGroups }
    let _: (UINavigationItem, [UIBarButtonItemGroup]) -> Void = { $0.centerItemGroups = $1 }
    r.record("compiled", true)
}
