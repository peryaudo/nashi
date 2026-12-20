// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_scientific_caption_samples(_ r: Recorder) {
    let strings = ["{+3,-4e2,.25,7E-3}"]
    let fields = strings.map { text -> [String] in
        let value = NSCoder.uiEdgeInsets(for: text)
        return [value.top, value.left, value.bottom, value.right].map {
            String(Double($0).bitPattern, radix: 16)
        }
    }
    r.record("fields", fields)
}
