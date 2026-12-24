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
func probe_SwiftUI_Gradients_stops_assignment(_ r: Recorder) {
    let palette: [Color] = [paint(1, 0, 0), paint(0, 0, 1), paint(0, 1, 0)]
    var stop = Gradient.Stop(color: palette[0], location: 0.25)
    r.record("initial", describe([stop], palette))
    stop.color = palette[1]
    stop.location = 0.75
    r.record("changed", describe([stop], palette))
    var gradient = Gradient(colors: [palette[2]])
    gradient.stops.append(stop)
    r.record("appended", describe(gradient.stops, palette))
    gradient.stops[0].location = 0.5
    r.record("edited", describe(gradient.stops, palette))
    gradient.stops = []
    r.record("emptied", describe(gradient.stops, palette))
}
