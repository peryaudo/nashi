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

private func compare(_ r: Recorder, _ key: String, _ first: Color, _ second: Color) {
    r.record(key + ".equal", first == second)
    r.record(key + ".sameHash", first.hashValue == second.hashValue)
}

@MainActor
func probe_SwiftUI_Color_hare_past_windmill(_ r: Recorder) {
    let color = Color("NashiUnlistedShade", bundle: .main)
    observeSchemes(r, "unlisted", color.opacity(0.5))
    compare(r, "repeated", color, Color("NashiUnlistedShade", bundle: .main))
}
