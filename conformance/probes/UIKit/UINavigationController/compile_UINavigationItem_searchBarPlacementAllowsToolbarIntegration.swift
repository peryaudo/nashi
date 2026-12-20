// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_searchBarPlacementAllowsToolbarIntegration(_ r: Recorder) {
    let _: (UINavigationItem) -> Bool = { $0.searchBarPlacementAllowsToolbarIntegration }
    let _: (UINavigationItem, Bool) -> Void = { $0.searchBarPlacementAllowsToolbarIntegration = $1 }
    r.record("compiled", true)
}
