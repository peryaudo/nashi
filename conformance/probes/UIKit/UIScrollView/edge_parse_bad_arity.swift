// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_parse_bad_arity(_ r: Recorder) {
    let strings = ["", "1,2,3,4", "{1,2,3}", "{1,2,3,4,5}"]
    let fields = strings.map { text -> [String] in
        let value = NSCoder.uiEdgeInsets(for: text)
        return [value.top, value.left, value.bottom, value.right].map {
            String(Double($0).bitPattern, radix: 16)
        }
    }
    r.record("fields", fields)
}
