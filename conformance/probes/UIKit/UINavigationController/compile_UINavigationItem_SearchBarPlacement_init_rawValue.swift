// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_SearchBarPlacement_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UINavigationItem.SearchBarPlacement? = { UINavigationItem.SearchBarPlacement(rawValue: $0) }
    r.record("compiled", true)
}
