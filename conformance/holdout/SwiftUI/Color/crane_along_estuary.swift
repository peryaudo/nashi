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
func probe_SwiftUI_Color_crane_along_estuary(_ r: Recorder) {
    var value = Color.Resolved(colorSpace: .displayP3, red: 0.7, green: 0.3, blue: 0.9, opacity: 0.45)
    r.record("made", bits(value))
    value.linearGreen = 0.65
    value.blue = 0.05
    r.record("changed", bits(value))
    r.record("resolved", bits(Color(value).resolve(in: environment(.dark))))
    observeCG(r, "cg", value.cgColor)
}
