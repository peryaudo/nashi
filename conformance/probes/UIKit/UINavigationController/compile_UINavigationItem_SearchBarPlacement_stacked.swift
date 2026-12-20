// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_SearchBarPlacement_stacked(_ r: Recorder) {
    let _: UINavigationItem.SearchBarPlacement = .stacked
    r.record("compiled", true)
}
