// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_contentLayoutGuide(_ r: Recorder) {
    let _: (UIScrollView) -> UILayoutGuide = { $0.contentLayoutGuide }
    r.record("compiled", true)
}
