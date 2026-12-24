// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ first: Color, _ second: Color) {
    r.record(key + ".equal", first == second)
    r.record(key + ".sameHash", first.hashValue == second.hashValue)
}

@MainActor
func probe_SwiftUI_Color_equality_across_sources(_ r: Recorder) {
    let own = Color(red: 0.25, green: 0.5, blue: 0.75)
    compare(r, "uicolor", own, Color(uiColor: UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)))
    compare(r, "cgcolor", own, Color(cgColor: CGColor(srgbRed: 0.25, green: 0.5, blue: 0.75, alpha: 1)))
    compare(r, "resolved", own, Color(Color.Resolved(red: 0.25, green: 0.5, blue: 0.75)))
}
