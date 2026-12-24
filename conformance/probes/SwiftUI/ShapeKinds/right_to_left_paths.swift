// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func number(_ value: CGFloat) -> Any {
    let d = Double(value)
    if d.isFinite { return d }
    return String(d)
}

private func coordinates(_ point: CGPoint) -> [Any] {
    [number(point.x), number(point.y)]
}

private func box(_ rect: CGRect) -> [Any] {
    if rect.isNull { return [] }
    return [number(rect.origin.x), number(rect.origin.y), number(rect.size.width), number(rect.size.height)]
}

private func values(_ path: Path) -> [String: Any] {
    var elements: [[String: Any]] = []
    path.forEach { element in
        switch element {
        case .move(let point):
            elements.append(["kind": "move", "points": [coordinates(point)]])
        case .line(let point):
            elements.append(["kind": "line", "points": [coordinates(point)]])
        case .quadCurve(let point, let control):
            elements.append(["kind": "quad", "points": [coordinates(point), coordinates(control)]])
        case .curve(let point, let control1, let control2):
            elements.append(["kind": "curve", "points": [coordinates(point), coordinates(control1), coordinates(control2)]])
        case .closeSubpath:
            elements.append(["kind": "close"])
        @unknown default:
            elements.append(["kind": "unknown"])
        }
    }
    let current: [Any] = path.currentPoint.map(coordinates) ?? []
    return ["elements": elements, "bounds": box(path.boundingRect), "current": current, "empty": path.isEmpty]
}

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

private final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [Path] = []
    func append(_ path: Path) {
        lock.lock()
        defer { lock.unlock() }
        if !stored.contains(path) { stored.append(path) }
    }
    var paths: [Path] {
        lock.lock()
        defer { lock.unlock() }
        return stored
    }
}

private struct Recorded<Base: Shape>: Shape {
    let base: Base
    let log: Log
    func path(in rect: CGRect) -> Path {
        let path = base.path(in: rect)
        log.append(path)
        return path
    }
}

@MainActor
func probe_SwiftUI_ShapeKinds_right_to_left_paths(_ r: Recorder) {
    let shape = UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 10, style: .circular)
    for (label, direction) in [("leftToRight", LayoutDirection.leftToRight), ("rightToLeft", LayoutDirection.rightToLeft)] {
        let log = Log()
        observe(r, label, Recorded(base: shape, log: log).measured("shape").frame(width: 80, height: 50)
            .environment(\.layoutDirection, direction))
        r.record(label + "Paths", log.paths.map(values))
    }
}
