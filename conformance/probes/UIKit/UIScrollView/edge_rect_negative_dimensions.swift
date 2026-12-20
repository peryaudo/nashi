// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_rect_negative_dimensions(_ r: Recorder) {
    let rect: CGRect = CGRect(x: 10, y: 20, width: -100, height: -80)
    let insets: UIEdgeInsets = UIEdgeInsets(top: 3, left: 7, bottom: 11, right: 13)
    let result = rect.inset(by: insets)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("components", components.map { String(Double($0).bitPattern, radix: 16) })
    r.record("classification", [result.isNull, result.isInfinite, result.isEmpty])
}
