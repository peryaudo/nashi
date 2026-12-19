// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_window(_ r: Recorder) {
    let _: (UIView) -> UIWindow? = { $0.window }
    r.record("compiled", true)
}
