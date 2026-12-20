// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_SearchBarPlacement_integratedCentered(_ r: Recorder) {
    let _: UINavigationItem.SearchBarPlacement = .integratedCentered
    r.record("compiled", true)
}
