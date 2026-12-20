// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_style(_ r: Recorder) {
    let _: (UINavigationItem) -> UINavigationItem.ItemStyle = { $0.style }
    let _: (UINavigationItem, UINavigationItem.ItemStyle) -> Void = { $0.style = $1 }
    r.record("compiled", true)
}
