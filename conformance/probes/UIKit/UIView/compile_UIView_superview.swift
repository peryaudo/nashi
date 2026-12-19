// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_superview(_ r: Recorder) {
    let _: (UIView) -> UIView? = { $0.superview }
    r.record("compiled", true)
}
