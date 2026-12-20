// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_rect_rounding_order(_ r: Recorder) {
    let rect = CGRect(x: 0, y: 0, width: 1, height: 80)
    let insets = UIEdgeInsets(top: 0, left: 1e16, bottom: 0, right: -1e16)
    let result = rect.inset(by: insets)
    r.record("width", String(Double(result.size.width).bitPattern, radix: 16))
}
