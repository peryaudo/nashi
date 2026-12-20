// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_string_precision(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: 1.0 / 3.0, left: 0.1, bottom: 1234567.125, right: 1e-7), UIEdgeInsets(top: 1e20, left: -0.1, bottom: -1e-7, right: 1.0 / 3.0)]
    r.record("strings", values.map { NSCoder.string(for: $0) })
}
