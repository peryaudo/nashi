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

private func compare(_ r: Recorder, _ key: String, _ first: Color, _ second: Color) {
    r.record(key + ".equal", first == second)
    r.record(key + ".sameHash", first.hashValue == second.hashValue)
}

private func adaptive(_ light: (CGFloat, CGFloat, CGFloat), _ dark: (CGFloat, CGFloat, CGFloat)) -> UIColor {
    UIColor { traits in
        let value = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: value.0, green: value.1, blue: value.2, alpha: 1)
    }
}

@MainActor
func probe_SwiftUI_Color_uicolor_unlabelled_initializer(_ r: Recorder) {
    let source = adaptive((0.2, 0.3, 0.4), (0.7, 0.6, 0.5))
    observeSchemes(r, "unlabelled", Color(source))
    compare(r, "forms", Color(source), Color(uiColor: source))
}
