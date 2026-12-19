// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_removeLayoutGuide(_ r: Recorder) {
    let _: (UIView, UILayoutGuide) -> Void = { $0.removeLayoutGuide($1) }
    r.record("compiled", true)
}
