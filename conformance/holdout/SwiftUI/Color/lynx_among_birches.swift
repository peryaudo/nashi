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

private func observeCG(_ r: Recorder, _ key: String, _ color: CGColor?) {
    r.record(key + ".present", color != nil)
    guard let color else { return }
    r.record(key + ".space", color.colorSpace?.name.map { $0 as String })
    r.record(key + ".components", color.components?.map { Double($0) })
}

@MainActor
func probe_SwiftUI_Color_lynx_among_birches(_ r: Recorder) {
    let source = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: [1.3, -0.2, 0.55, 0.8])!
    let color = Color(cgColor: source)
    observe(r, "extended", color)
    observeCG(r, "cg", color.cgColor)
    observe(r, "srgb", Color(cgColor: CGColor(srgbRed: 0.9, green: 0.1, blue: 0.45, alpha: 0.2)))
}
