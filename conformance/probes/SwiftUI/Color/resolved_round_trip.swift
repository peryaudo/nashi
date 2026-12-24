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

private func bits(_ c: Color.Resolved) -> [String] {
    [c.red, c.green, c.blue, c.opacity, c.linearRed, c.linearGreen, c.linearBlue]
        .map { String($0.bitPattern, radix: 16) }
}

private func observeCG(_ r: Recorder, _ key: String, _ color: CGColor?) {
    r.record(key + ".present", color != nil)
    guard let color else { return }
    r.record(key + ".space", color.colorSpace?.name.map { $0 as String })
    r.record(key + ".components", color.components?.map { Double($0) })
}

@MainActor
func probe_SwiftUI_Color_resolved_round_trip(_ r: Recorder) {
    let value = Color.Resolved(colorSpace: .sRGBLinear, red: 0.2, green: -0.1, blue: 1.2, opacity: 0.7)
    let color = Color(value)
    r.record("before", bits(value))
    r.record("light", bits(color.resolve(in: environment(.light))))
    r.record("dark", bits(color.resolve(in: environment(.dark))))
    observeCG(r, "cg", color.cgColor)
}
