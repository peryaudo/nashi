// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func components(_ c: Color.Resolved) -> [Double] {
    [Double(c.red), Double(c.green), Double(c.blue), Double(c.opacity)]
}

private func linearComponents(_ c: Color.Resolved) -> [Double] {
    [Double(c.linearRed), Double(c.linearGreen), Double(c.linearBlue), Double(c.opacity)]
}

private func environment(_ scheme: ColorScheme) -> EnvironmentValues {
    var values = EnvironmentValues()
    values.colorScheme = scheme
    return values
}

@MainActor
private func observeMix(_ r: Recorder, _ key: String, _ first: Color, _ second: Color,
                        _ fractions: [Double], _ space: Gradient.ColorSpace) {
    for (index, fraction) in fractions.enumerated() {
        let resolved = first.mix(with: second, by: fraction, in: space).resolve(in: environment(.light))
        r.record(key + "." + String(index), components(resolved), as: .color)
        r.record(key + ".linear" + String(index), linearComponents(resolved), as: .color)
    }
}

@MainActor
func probe_SwiftUI_Color_mix_black_white_spaces(_ r: Recorder) {
    observeMix(r, "device", Color(white: 0), Color(white: 1), [0.25, 0.5], .device)
    observeMix(r, "perceptual", Color(white: 0), Color(white: 1), [0.25, 0.5], .perceptual)
}
