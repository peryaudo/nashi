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

@MainActor
func probe_SwiftUI_Color_mole_below_terrace(_ r: Recorder) {
    let value = Color.Resolved(colorSpace: .sRGBLinear, red: 0.125, green: -0.5, blue: 2, opacity: 0.75)
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let data = try? encoder.encode(value)
    r.record("text", data.map { String(decoding: $0, as: UTF8.self) })
    let decoded = data.flatMap { try? JSONDecoder().decode(Color.Resolved.self, from: $0) }
    r.record("decoded", decoded.map { components($0) })
    r.record("equal", decoded == value)
    r.record("sameHash", decoded?.hashValue == value.hashValue)
}
