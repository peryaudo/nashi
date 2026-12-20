// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_BackButtonDisplayMode_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UINavigationItem.BackButtonDisplayMode? = { UINavigationItem.BackButtonDisplayMode(rawValue: $0) }
    r.record("compiled", true)
}
