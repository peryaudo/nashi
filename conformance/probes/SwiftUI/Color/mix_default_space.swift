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
func probe_SwiftUI_Color_mix_default_space(_ r: Recorder) {
    let first = Color(red: 1, green: 0.8, blue: 0)
    let second = Color(red: 0, green: 0.2, blue: 0.9)
    r.record("defaulted", components(first.mix(with: second, by: 0.5).resolve(in: environment(.light))), as: .color)
}
