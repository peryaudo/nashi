// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_focusEffect(_ r: Recorder) {
    let _: (UIView) -> UIFocusEffect? = { $0.focusEffect }
    let _: (UIView, UIFocusEffect?) -> Void = { $0.focusEffect = $1 }
    r.record("compiled", true)
}
