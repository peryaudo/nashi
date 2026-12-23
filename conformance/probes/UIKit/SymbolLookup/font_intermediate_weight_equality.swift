// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_font_intermediate_weight_equality(_ r: Recorder) {
    let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    for raw in [0.1, 0.15, 0.27, 0.35] as [CGFloat] {
        let c = UIImage.SymbolConfiguration(font: UIFont.systemFont(ofSize: 17, weight: UIFont.Weight(rawValue: raw)))
        r.record(String(describing: Double(raw)), weights.map { c == UIImage.SymbolConfiguration(pointSize: 17, weight: $0) })
    }
}
