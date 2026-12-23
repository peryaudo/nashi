// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_point_size_unusable_with_weight(_ r: Recorder) {
    let values: [(String, CGFloat)] = [("zero", 0), ("negative", -12), ("nan", .nan)]
    let others: [(String, UIImage.SymbolConfiguration)] = [
        ("weightOnly", UIImage.SymbolConfiguration(weight: .bold)),
        ("seventeen", UIImage.SymbolConfiguration(pointSize: 17, weight: .bold)),
        ("unspecified", .unspecified)]
    for (label, p) in values {
        let c = UIImage.SymbolConfiguration(pointSize: p, weight: .bold)
        r.record(label, others.map { [c == $0.1, c.isEqual(to: $0.1)] })
    }
}
