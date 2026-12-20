// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_barHideOnTapGestureRecognizer(_ r: Recorder) {
    let _: (UINavigationController) -> UITapGestureRecognizer = { $0.barHideOnTapGestureRecognizer }
    r.record("compiled", true)
}
