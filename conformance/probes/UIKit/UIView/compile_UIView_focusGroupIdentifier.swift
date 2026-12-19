// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_focusGroupIdentifier(_ r: Recorder) {
    let _: (UIView) -> String? = { $0.focusGroupIdentifier }
    let _: (UIView, String?) -> Void = { $0.focusGroupIdentifier = $1 }
    r.record("compiled", true)
}
