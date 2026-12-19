// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_frameLayoutGuide(_ r: Recorder) {
    let _: (UIScrollView) -> UILayoutGuide = { $0.frameLayoutGuide }
    r.record("compiled", true)
}
