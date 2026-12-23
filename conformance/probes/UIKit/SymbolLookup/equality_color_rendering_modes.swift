// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_color_rendering_modes(_ r: Recorder) {
    let modes: [UIImage.SymbolColorRenderingMode] = [.automatic, .flat, .gradient]
    let made = modes.map { UIImage.SymbolConfiguration(colorRenderingMode: $0) }
    for (i, c) in made.enumerated() {
        r.record(String(i), made.map { c == $0 } + [c == .unspecified, c == UIImage.SymbolConfiguration.preferringMonochrome()])
        let combined = UIImage.SymbolConfiguration(pointSize: 34).applying(c)
        r.record("applied\(i)", [combined == UIImage.SymbolConfiguration(pointSize: 34), combined == c])
    }
    let replaced = made[1].applying(made[2])
    r.record("latterWins", [replaced == made[1], replaced == made[2]])
}
