// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_searchBarPlacement(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationItem.SearchBarPlacement = { $0.searchBarPlacement }
    r.record("compiled", true)
}
