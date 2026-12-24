// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

private func describe(_ stops: [Gradient.Stop], _ palette: [Color]) -> [[String: Double]] {
    stops.map { ["color": Double(palette.firstIndex(of: $0.color) ?? -1), "location": Double($0.location)] }
}

@MainActor
func probe_SwiftUI_Gradients_stops_kept_as_given(_ r: Recorder) {
    let palette: [Color] = [paint(1, 0, 0), paint(0, 0, 1), paint(0, 1, 0)]
    let gradient = Gradient(stops: [Gradient.Stop(color: palette[0], location: 1.5), Gradient.Stop(color: palette[1], location: -0.5), Gradient.Stop(color: palette[2], location: 0.5)])
    r.record("stops", describe(gradient.stops, palette))
}
