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
func probe_SwiftUI_Color_cgcolor_wide_and_device_spaces(_ r: Recorder) {
    let wide = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.displayP3)!, components: [1, 0, 0, 1])!
    observe(r, "wide", Color(cgColor: wide))
    let device = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.2, 0.4, 0.6, 0.5])!
    observe(r, "deviceColor", Color(cgColor: device))
    let gray = CGColor(colorSpace: CGColorSpaceCreateDeviceGray(), components: [0.3, 0.5])!
    observe(r, "deviceGray", Color(cgColor: gray))
}
