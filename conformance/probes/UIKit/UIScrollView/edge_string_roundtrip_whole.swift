// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_string_roundtrip_whole(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40), UIEdgeInsets(top: 0, left: -0.0, bottom: -1.5, right: 2)]
    let decoded = values.map { NSCoder.uiEdgeInsets(for: NSCoder.string(for: $0)) }
    r.record("fields", decoded.map { value in
        [value.top, value.left, value.bottom, value.right].map {
            String(Double($0).bitPattern, radix: 16)
        }
    })
}
