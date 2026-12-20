// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UINavigationItem_ItemStyle(_ r: Recorder) {
    let _: UINavigationItem.ItemStyle.Type = UINavigationItem.ItemStyle.self
    r.record("compiled", true)
}
