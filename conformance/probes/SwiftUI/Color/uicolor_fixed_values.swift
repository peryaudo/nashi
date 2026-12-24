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
private func observeSchemes(_ r: Recorder, _ key: String, _ color: Color) {
    for (name, scheme) in [("light", ColorScheme.light), ("dark", ColorScheme.dark)] {
        let resolved = color.resolve(in: environment(scheme))
        r.record(key + "." + name, components(resolved))
        r.record(key + "." + name + "Linear", linearComponents(resolved))
    }
}

private func observeCG(_ r: Recorder, _ key: String, _ color: CGColor?) {
    r.record(key + ".present", color != nil)
    guard let color else { return }
    r.record(key + ".space", color.colorSpace?.name.map { $0 as String })
    r.record(key + ".components", color.components?.map { Double($0) })
}

@MainActor
func probe_SwiftUI_Color_uicolor_fixed_values(_ r: Recorder) {
    let cases: [(String, UIColor)] = [
        ("rgb", UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)),
        ("gray", UIColor(white: 0.35, alpha: 1)),
        ("clear", UIColor.clear),
        ("wide", UIColor(cgColor: CGColor(colorSpace: CGColorSpace(name: CGColorSpace.displayP3)!, components: [1, 0, 0, 1])!))
    ]
    for (name, source) in cases {
        let color = Color(uiColor: source)
        observeSchemes(r, name, color)
        observeCG(r, name + ".cg", color.cgColor)
    }
}
