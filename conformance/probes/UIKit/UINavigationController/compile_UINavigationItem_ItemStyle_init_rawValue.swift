// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_ItemStyle_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UINavigationItem.ItemStyle? = { UINavigationItem.ItemStyle(rawValue: $0) }
    r.record("compiled", true)
}
