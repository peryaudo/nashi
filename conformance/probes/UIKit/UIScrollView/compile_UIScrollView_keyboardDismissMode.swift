// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_keyboardDismissMode(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollView.KeyboardDismissMode = { $0.keyboardDismissMode }
    let _: (UIScrollView, UIScrollView.KeyboardDismissMode) -> Void = { $0.keyboardDismissMode = $1 }
    r.record("compiled", true)
}
