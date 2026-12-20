// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_searchController(_ r: Recorder) {
    let _: (UINavigationItem) -> UISearchController? = { $0.searchController }
    let _: (UINavigationItem, UISearchController?) -> Void = { $0.searchController = $1 }
    r.record("compiled", true)
}
