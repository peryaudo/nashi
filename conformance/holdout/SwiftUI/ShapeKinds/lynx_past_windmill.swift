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
    var advance: (() -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, proposals: [CGSize] = []) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record(label + "Frames", journal.frames, as: .geometry)
    for (index, proposal) in proposals.enumerated() {
        let size = host.sizeThatFits(in: proposal)
        r.record(label + "Fit" + String(index), [Double(size.width), Double(size.height)], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_ShapeKinds_lynx_past_windmill(_ r: Recorder) {
    let style = StrokeStyle(lineWidth: 9)
    observe(r, "row", HStack(spacing: 7) {
        Ellipse().fill(style: FillStyle()).measured("filled").frame(width: 67, height: 38)
        Ellipse().stroke(Color.blue, lineWidth: 22).measured("stroked").frame(width: 67, height: 38)
        Ellipse().strokeBorder(style: style).measured("bordered").frame(width: 38, height: 67)
        Capsule().stroke(style: style).measured("outline").frame(width: 67, height: 38)
    }.measured("stack"))
}
