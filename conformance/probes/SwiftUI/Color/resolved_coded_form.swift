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
func probe_SwiftUI_Color_resolved_coded_form(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let values = [
        ("opaque", Color.Resolved(red: 0.25, green: 0.5, blue: 1)),
        ("faded", Color.Resolved(red: 0, green: 0.5, blue: 1, opacity: 0.5))
    ]
    for (name, value) in values {
        let data = try? encoder.encode(value)
        r.record(name + ".text", data.map { String(decoding: $0, as: UTF8.self) })
        let list = data.flatMap { try? JSONDecoder().decode([Float].self, from: $0) }
        r.record(name + ".list", list.map { $0.map { Double($0) } })
        let decoded = data.flatMap { try? JSONDecoder().decode(Color.Resolved.self, from: $0) }
        r.record(name + ".decoded", decoded.map { components($0) })
    }
}
