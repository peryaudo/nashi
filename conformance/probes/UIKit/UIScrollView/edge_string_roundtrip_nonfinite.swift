// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_string_roundtrip_nonfinite(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: .nan, left: .infinity, bottom: -.infinity, right: 4)]
    let decoded = values.map { NSCoder.uiEdgeInsets(for: NSCoder.string(for: $0)) }
    r.record("fields", decoded.map { value in
        [value.top, value.left, value.bottom, value.right].map {
            String(Double($0).bitPattern, radix: 16)
        }
    })
}
