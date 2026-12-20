// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_SearchBarPlacement_integratedButton(_ r: Recorder) {
    let _: UINavigationItem.SearchBarPlacement = .integratedButton
    r.record("compiled", true)
}
