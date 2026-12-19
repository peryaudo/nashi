// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_removeConstraint(_ r: Recorder) {
    let _: (UIView, NSLayoutConstraint) -> Void = { $0.removeConstraint($1) }
    r.record("compiled", true)
}
