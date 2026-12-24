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
func probe_SwiftUI_Color_mix_toward_clear(_ r: Recorder) {
    observeMix(r, "device", Color(red: 0.9, green: 0.5, blue: 0.1), Color(red: 0, green: 0, blue: 0, opacity: 0), [0.25, 0.5, 1], .device)
    observeMix(r, "perceptual", Color(red: 0.9, green: 0.5, blue: 0.1), Color(red: 0, green: 0, blue: 0, opacity: 0), [0.25, 0.5, 1], .perceptual)
}
