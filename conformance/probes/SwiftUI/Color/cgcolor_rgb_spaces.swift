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
func probe_SwiftUI_Color_cgcolor_rgb_spaces(_ r: Recorder) {
    let names: [(String, CFString)] = [
        ("standard", CGColorSpace.sRGB), ("extended", CGColorSpace.extendedSRGB),
        ("linear", CGColorSpace.linearSRGB), ("extendedLinear", CGColorSpace.extendedLinearSRGB)
    ]
    for (name, spaceName) in names {
        let source = CGColor(colorSpace: CGColorSpace(name: spaceName)!, components: [0.2, 0.4, 0.6, 0.5])!
        let color = Color(cgColor: source)
        observe(r, name, color)
        observeCG(r, name + ".cg", color.cgColor)
    }
}
