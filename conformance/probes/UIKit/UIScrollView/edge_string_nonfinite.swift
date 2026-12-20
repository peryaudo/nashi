// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_string_nonfinite(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: .nan, left: .infinity, bottom: -.infinity, right: 4)]
    r.record("strings", values.map { NSCoder.string(for: $0) })
}
