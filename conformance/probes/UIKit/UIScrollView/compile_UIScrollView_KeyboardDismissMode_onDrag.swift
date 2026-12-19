// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_KeyboardDismissMode_onDrag(_ r: Recorder) {
    let _: UIScrollView.KeyboardDismissMode = UIScrollView.KeyboardDismissMode.onDrag
    r.record("compiled", true)
}
