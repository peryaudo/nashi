// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_draw_for(_ r: Recorder) {
    let _: (UIView, CGRect, UIViewPrintFormatter) -> Void = { $0.draw($1, for: $2) }
    r.record("compiled", true)
}
