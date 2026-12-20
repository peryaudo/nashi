// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_reversed_canvas_margin(_ r: Recorder) {
    let rect: CGRect = CGRect(x: 9, y: 14, width: -60, height: -75)
    let insets: UIEdgeInsets = UIEdgeInsets(top: 4, left: 11, bottom: 7, right: 15)
    let result = rect.inset(by: insets)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("components", components.map { String(Double($0).bitPattern, radix: 16) })
    r.record("classification", [result.isNull, result.isInfinite, result.isEmpty])
}
