// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_enum_weight_values(_ r: Recorder) {
    let cases: [UIImage.SymbolWeight] = [.unspecified, .ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    r.record("raw", cases.map { $0.rawValue })
    for raw in [-1, 0, 9, 10, 99] {
        r.record("init\(raw)", UIImage.SymbolWeight(rawValue: raw)?.rawValue ?? -999)
    }
}
