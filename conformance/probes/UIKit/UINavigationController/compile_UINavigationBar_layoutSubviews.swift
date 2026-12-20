// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_layoutSubviews(_ r: Recorder) {
    let _: (UINavigationBar) -> Void = { $0.layoutSubviews() }
    r.record("compiled", true)
}
