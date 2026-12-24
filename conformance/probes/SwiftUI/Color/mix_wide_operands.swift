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
func probe_SwiftUI_Color_mix_wide_operands(_ r: Recorder) {
    let first = Color(.displayP3, red: 0, green: 1, blue: 0)
    let second = Color(.sRGBLinear, red: 1.5, green: -0.2, blue: 0.5)
    observeMix(r, "device", first, second, [0.5], .device)
    observeMix(r, "perceptual", first, second, [0.5], .perceptual)
}
