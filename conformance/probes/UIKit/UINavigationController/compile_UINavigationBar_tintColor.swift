// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_tintColor(_ r: Recorder) {
    let _: (UINavigationBar) -> UIColor? = { $0.tintColor }
    let _: (UINavigationBar, UIColor?) -> Void = { $0.tintColor = $1 }
    r.record("compiled", true)
}
