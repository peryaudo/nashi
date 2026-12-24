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
func probe_SwiftUI_ShapeKinds_newt_within_marsh(_ r: Recorder) {
    observe(r, "row", HStack(spacing: 7) {
        Circle().measured("circle").frame(width: 37, height: 93).measured("circleOuter")
        Ellipse().measured("ellipse").frame(width: 101, height: 29)
        Capsule(style: .circular).inset(by: 6).measured("capsule").frame(width: 55, height: 61)
        Path(ellipseIn: CGRect(x: -3, y: 2, width: 90, height: 11)).measured("path").frame(width: 33, height: 44)
    }.measured("stack"))
    observe(r, "unbounded", UnevenRoundedRectangle(bottomLeadingRadius: 40).measured("shape").fixedSize().measured("outer"),
            proposals: [CGSize(width: 123, height: 45), CGSize(width: 18, height: 210)])
}
