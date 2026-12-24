// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

@MainActor
func probe_SwiftUI_Gradients_walrus_beneath_glacier(_ r: Recorder) {
    let palette: [Color] = [paint(0.2, 0.7, 0.3), Color.clear, paint(0.5, 0.5, 0.1), Color.white, paint(0.3, 0.2, 0.6), Color.black, paint(0.8, 0.8, 0.8)]
    for count in 0...palette.count {
        let gradient = Gradient(colors: Array(palette.prefix(count)))
        r.record("locations" + String(count), gradient.stops.map { Double($0.location) })
        r.record("colorsKept" + String(count), gradient.stops.map(\.color) == Array(palette.prefix(count)))
    }
}
