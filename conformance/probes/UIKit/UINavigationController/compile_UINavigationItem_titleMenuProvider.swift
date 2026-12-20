// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_titleMenuProvider(_ r: Recorder) {
    let _: (UINavigationItem) -> (([UIMenuElement]) -> UIMenu?)? = { $0.titleMenuProvider }
    let _: (UINavigationItem, (([UIMenuElement]) -> UIMenu?)?) -> Void = { $0.titleMenuProvider = $1 }
    r.record("compiled", true)
}
