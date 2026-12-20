// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_LargeTitleDisplayMode_always(_ r: Recorder) {
    let _: UINavigationItem.LargeTitleDisplayMode = .always
    r.record("compiled", true)
}
