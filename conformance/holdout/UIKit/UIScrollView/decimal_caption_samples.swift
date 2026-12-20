// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_decimal_caption_samples(_ r: Recorder) {
    let values: [UIEdgeInsets] = [UIEdgeInsets(top: 2.0 / 7.0, left: 0.2, bottom: 7654321.25, right: 1e-8)]
    r.record("strings", values.map { NSCoder.string(for: $0) })
}
