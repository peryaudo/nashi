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
func probe_SwiftUI_Color_resolved_decoding_rejects(_ r: Recorder) {
    for (name, text) in [("empty", "{}"), ("short", "[0.5]"), ("string", "\"red\""), ("four", "[0.25,0.5,1,0.5]")] {
        let decoded = try? JSONDecoder().decode(Color.Resolved.self, from: Data(text.utf8))
        r.record(name, decoded.map { components($0) })
    }
}
