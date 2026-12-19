// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_viewPrintFormatter(_ r: Recorder) {
    let _: (UIView) -> UIViewPrintFormatter = { $0.viewPrintFormatter() }
    r.record("compiled", true)
}
