// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_barStyle(_ r: Recorder) {
    let _: (UINavigationBar) -> UIBarStyle = { $0.barStyle }
    let _: (UINavigationBar, UIBarStyle) -> Void = { $0.barStyle = $1 }
    r.record("compiled", true)
}
