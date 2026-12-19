// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsetsEqualToEdgeInsets(_ r: Recorder) {
    let _: (UIEdgeInsets, UIEdgeInsets) -> Bool = UIEdgeInsetsEqualToEdgeInsets
    r.record("compiled", true)
}
