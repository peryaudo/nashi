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

@MainActor
func probe_SwiftUI_Color_standard_colors_both_schemes(_ r: Recorder) {
    let cases: [(String, Color)] = [
        ("black", .black), ("blue", .blue), ("brown", .brown), ("clear", .clear), ("cyan", .cyan),
        ("gray", .gray), ("green", .green), ("indigo", .indigo), ("mint", .mint), ("orange", .orange),
        ("pink", .pink), ("purple", .purple), ("red", .red), ("teal", .teal), ("white", .white), ("yellow", .yellow)
    ]
    for (name, color) in cases { observeSchemes(r, name, color) }
}
