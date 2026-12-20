// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_puzzling_caption_tokens(_ r: Recorder) {
    let strings = ["{8, 9, bad, 7}", "{8, 9, 6, 7} suffix"]
    let fields = strings.map { text -> [String] in
        let value = NSCoder.uiEdgeInsets(for: text)
        return [value.top, value.left, value.bottom, value.right].map {
            String(Double($0).bitPattern, radix: 16)
        }
    }
    r.record("fields", fields)
}
