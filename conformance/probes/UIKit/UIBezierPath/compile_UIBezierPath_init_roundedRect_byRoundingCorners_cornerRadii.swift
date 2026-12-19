// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_roundedRect_byRoundingCorners_cornerRadii(_ r: Recorder) {
    let call: (CGRect, UIRectCorner, CGSize) -> UIBezierPath = { a0, a1, a2 in UIBezierPath(roundedRect: a0, byRoundingCorners: a1, cornerRadii: a2) }
    _ = call
    r.record("compiles", true)
}
