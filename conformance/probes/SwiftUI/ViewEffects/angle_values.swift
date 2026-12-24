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
func probe_SwiftUI_ViewEffects_angle_values(_ r: Recorder) {
    let values = [Angle(), .zero, .degrees(180), .radians(Double.pi / 2), Angle(degrees: -450), Angle(radians: 10)]
    r.record("degrees", values.map { $0.degrees })
    r.record("radians", values.map { $0.radians })
    var changed = Angle(degrees: 90)
    changed.radians = Double.pi
    r.record("changed", changed.degrees)
    r.record("order", [Angle.degrees(10) < .degrees(20), .degrees(370) < .degrees(20), .degrees(360) == .zero,
                       .degrees(180) == .radians(Double.pi)])
    r.record("set", Set([Angle.degrees(0), .zero, .radians(0), .degrees(1)]).count)
}
