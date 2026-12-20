// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_preferredSearchBarPlacement(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationItem.SearchBarPlacement = { $0.preferredSearchBarPlacement }
    let _: (UINavigationItem, UINavigationItem.SearchBarPlacement) -> Void = { $0.preferredSearchBarPlacement = $1 }
    r.record("compiled", true)
}
