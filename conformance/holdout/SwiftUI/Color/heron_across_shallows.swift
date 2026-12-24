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
func probe_SwiftUI_Color_heron_across_shallows(_ r: Recorder) {
    observe(r, "wide", Color(.displayP3, red: 0.9, green: 0.7, blue: 0.1, opacity: 0.35))
    observe(r, "whiteWide", Color(.displayP3, white: 0.72))
    observe(r, "whiteLinear", Color(.sRGBLinear, white: 0.72, opacity: 0.2))
}
