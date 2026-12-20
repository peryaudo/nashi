// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_BackButtonDisplayMode_default(_ r: Recorder) {
    let _: UINavigationItem.BackButtonDisplayMode = .`default`
    r.record("compiled", true)
}
