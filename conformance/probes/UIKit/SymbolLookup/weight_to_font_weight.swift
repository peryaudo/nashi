// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_weight_to_font_weight(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    let cases: [UIImage.SymbolWeight] = [.unspecified, .ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    for w in cases {
        r.record(String(w.rawValue), num(w.fontWeight().rawValue))
    }
}
