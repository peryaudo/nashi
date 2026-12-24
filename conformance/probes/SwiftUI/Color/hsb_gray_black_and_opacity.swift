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
private func observe(_ r: Recorder, _ key: String, _ color: Color) {
    let resolved = color.resolve(in: environment(.light))
    r.record(key + ".encoded", components(resolved))
    r.record(key + ".linear", linearComponents(resolved))
}

@MainActor
func probe_SwiftUI_Color_hsb_gray_black_and_opacity(_ r: Recorder) {
    observe(r, "gray", Color(hue: 0.3, saturation: 0, brightness: 0.8))
    observe(r, "black", Color(hue: 0.3, saturation: 0.6, brightness: 0))
    observe(r, "faded", Color(hue: 0.3, saturation: 0.6, brightness: 0.8, opacity: 0.25))
}
