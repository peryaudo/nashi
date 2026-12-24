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
func probe_SwiftUI_Color_resolved_encoded_setters(_ r: Recorder) {
    var value = Color.Resolved(red: 0.2, green: 0.4, blue: 0.6, opacity: 0.8)
    value.red = 0.1
    r.record("afterRed", bits(value))
    value.green = 1.0 / 3.0
    r.record("afterGreen", bits(value))
    value.blue = -0.5
    r.record("afterBlue", bits(value))
    value.opacity = 1.5
    r.record("afterOpacity", bits(value))
}
