// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_enum_scale_values(_ r: Recorder) {
    let cases: [UIImage.SymbolScale] = [.`default`, .unspecified, .small, .medium, .large]
    r.record("raw", cases.map { $0.rawValue })
    for raw in [-2, -1, 0, 3, 4, 99] {
        r.record("init\(raw)", UIImage.SymbolScale(rawValue: raw)?.rawValue ?? -999)
    }
}
