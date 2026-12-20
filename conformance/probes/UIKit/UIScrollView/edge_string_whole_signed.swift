// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_string_whole_signed(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40), UIEdgeInsets(top: 0, left: -0.0, bottom: -1.5, right: 2)]
    r.record("strings", values.map { NSCoder.string(for: $0) })
}
