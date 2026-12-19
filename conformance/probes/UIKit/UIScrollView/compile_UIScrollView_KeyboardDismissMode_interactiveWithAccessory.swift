// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_KeyboardDismissMode_interactiveWithAccessory(_ r: Recorder) {
    let _: UIScrollView.KeyboardDismissMode = UIScrollView.KeyboardDismissMode.interactiveWithAccessory
    r.record("compiled", true)
}
