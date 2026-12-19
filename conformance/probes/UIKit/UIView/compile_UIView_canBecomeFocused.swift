// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_canBecomeFocused(_ r: Recorder) {
    let _: (UIView) -> Bool = { $0.canBecomeFocused }
    r.record("compiled", true)
}
