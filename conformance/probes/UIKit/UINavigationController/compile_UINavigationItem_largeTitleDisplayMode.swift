// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_largeTitleDisplayMode(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationItem.LargeTitleDisplayMode = { $0.largeTitleDisplayMode }
    let _: (UINavigationItem, UINavigationItem.LargeTitleDisplayMode) -> Void = { $0.largeTitleDisplayMode = $1 }
    r.record("compiled", true)
}
