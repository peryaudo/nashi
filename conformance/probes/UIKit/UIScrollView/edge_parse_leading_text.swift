// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_parse_leading_text(_ r: Recorder) {
    let value = NSCoder.uiEdgeInsets(for: "prefix {1,2,3,4}")
    let fields = [value.top, value.left, value.bottom, value.right]
    r.record("fields", fields.map { String(Double($0).bitPattern, radix: 16) })
}
