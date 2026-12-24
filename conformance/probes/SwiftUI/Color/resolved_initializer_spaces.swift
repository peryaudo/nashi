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

private func bits(_ c: Color.Resolved) -> [String] {
    [c.red, c.green, c.blue, c.opacity, c.linearRed, c.linearGreen, c.linearBlue]
        .map { String($0.bitPattern, radix: 16) }
}

@MainActor
func probe_SwiftUI_Color_resolved_initializer_spaces(_ r: Recorder) {
    for (name, space) in [("encoded", Color.RGBColorSpace.sRGB), ("linear", .sRGBLinear), ("wide", .displayP3)] {
        let value = Color.Resolved(colorSpace: space, red: 0.2, green: 0.4, blue: 0.6, opacity: 0.8)
        r.record(name + ".encoded", components(value))
        r.record(name + ".linear", linearComponents(value))
    }
    let defaulted = Color.Resolved(red: 0.2, green: 0.4, blue: 0.6)
    r.record("defaulted", components(defaulted))
    r.record("defaultedBits", bits(defaulted))
}
