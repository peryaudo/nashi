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
func probe_SwiftUI_Color_equality_of_derived_colors(_ r: Recorder) {
    let base = Color(red: 0.2, green: 0.4, blue: 0.6)
    compare(r, "fullOpacity", base, base.opacity(1))
    compare(r, "halfTwice", base.opacity(0.5), base.opacity(0.5))
    compare(r, "halfComponents", base.opacity(0.5), Color(red: 0.2, green: 0.4, blue: 0.6, opacity: 0.5))
    compare(r, "mixZero", base, base.mix(with: .white, by: 0))
    compare(r, "mixRepeated", base.mix(with: .white, by: 0.5), base.mix(with: .white, by: 0.5))
}
