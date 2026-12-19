// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_addMotionEffect(_ r: Recorder) {
    let _: (UIView, UIMotionEffect) -> Void = { $0.addMotionEffect($1) }
    r.record("compiled", true)
}
