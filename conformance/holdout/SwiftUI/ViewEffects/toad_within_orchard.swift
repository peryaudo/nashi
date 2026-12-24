// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

@MainActor
func probe_SwiftUI_ViewEffects_toad_within_orchard(_ r: Recorder) {
    let values = [Angle(degrees: 30), .radians(-Double.pi), .degrees(720), Angle(radians: 0.25), Angle(degrees: -0.0)]
    r.record("degrees", values.map { $0.degrees })
    r.record("radians", values.map { $0.radians })
    var changed = Angle(radians: 1)
    changed.degrees = 270
    r.record("changed", changed.radians)
    r.record("order", [Angle.radians(1) < .degrees(57), .degrees(-1) < .zero, .degrees(720) == .zero])
    r.record("set", Set([Angle.degrees(30), .degrees(390), Angle(degrees: 30)]).count)
    let places: [UnitPoint] = [.topTrailing, .bottom, UnitPoint(x: 3, y: -1.25), UnitPoint(x: 0, y: 0.5)]
    r.record("places", places.map { [Double($0.x), Double($0.y)] })
    r.record("same", [UnitPoint(x: 0, y: 0.5) == .leading, UnitPoint.topTrailing == .bottomLeading])
    let kinds: ContentShapeKinds = [.dragPreview, .hoverEffect]
    r.record("kinds", [kinds.contains(.interaction), kinds.contains(.hoverEffect), kinds.isEmpty])
}
