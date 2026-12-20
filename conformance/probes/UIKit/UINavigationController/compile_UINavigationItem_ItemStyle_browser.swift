// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_ItemStyle_browser(_ r: Recorder) {
    let _: UINavigationItem.ItemStyle = .browser
    r.record("compiled", true)
}
