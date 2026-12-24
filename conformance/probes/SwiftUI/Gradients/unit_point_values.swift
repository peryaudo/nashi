// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

@MainActor
func probe_SwiftUI_Gradients_unit_point_values(_ r: Recorder) {
    let named: [(String, UnitPoint)] = [
        ("initial", UnitPoint()), ("zero", .zero), ("topLeading", .topLeading), ("top", .top),
        ("topTrailing", .topTrailing), ("leading", .leading), ("center", .center),
        ("trailing", .trailing), ("bottomLeading", .bottomLeading), ("bottom", .bottom),
        ("bottomTrailing", .bottomTrailing)
    ]
    for (name, point) in named {
        r.record(name, [Double(point.x), Double(point.y)])
    }
    var point = UnitPoint(x: 0.125, y: -3.5)
    r.record("made", [Double(point.x), Double(point.y)])
    point.x = -3.5
    point.y = 0.125
    r.record("assigned", [Double(point.x), Double(point.y)])
}
