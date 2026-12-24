// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// Pixels of an offscreen hierarchy drawing at three pixels per point.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func at(_ x: Int, _ y: Int) -> [Int] {
        guard x >= 0, x < width, y >= 0, y < height else { return [0, 0, 0, 0] }
        let offset = y * stride + x * 4
        return [Int(bytes[offset]), Int(bytes[offset + 1]), Int(bytes[offset + 2]), Int(bytes[offset + 3])]
    }
}

@MainActor
private func draw(_ view: UIView) -> Canvas? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return nil }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let stride = context.bytesPerRow
    let pointer = data.assumingMemoryBound(to: UInt8.self)
    let bytes = Array(UnsafeBufferPointer(start: pointer, count: stride * height))
    withExtendedLifetime(context) {}
    return Canvas(width: width, height: height, stride: stride, bytes: bytes)
}

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var events: [String] = []
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated {
                for (key, value) in found { journal.frames[key] = value }
            }
        }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

// Content of one color whose global frame is recorded under its name.
private struct Block: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = 60
    var height: CGFloat? = 40
    var body: some View {
        paint(0.1, 0.4, 0.8).frame(width: width, height: height).measured(name, journal)
    }
}

@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let own: [UIScrollView] = (view as? UIScrollView).map { [$0] } ?? []
    return own + view.subviews.flatMap { scrollViews($0) }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light, use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private struct Run {
    let start: Int
    var length: Int
    let color: [Int]
}

// Stretches of one color along a line of pixels.
private func runs(_ count: Int, _ pixel: (Int) -> [Int]) -> [Run] {
    var found: [Run] = []
    for index in 0..<count {
        let color = pixel(index)
        if let last = found.last, zip(last.color, color).allSatisfy({ abs($0 - $1) <= 2 }) {
            found[found.count - 1].length += 1
        } else {
            if found.count == 60 { break }
            found.append(Run(start: index, length: 1, color: color))
        }
    }
    return found
}

@MainActor
private func record(_ r: Recorder, _ key: String, _ found: [Run]) {
    guard !found.isEmpty else {
        r.record(key + "Runs", 0)
        return
    }
    r.record(key + "Runs", found.map { [Double($0.start) / 3, Double($0.length) / 3] }, as: .geometry)
    r.record(key + "Colors", found.map { $0.color.map { Double($0) / 255 } }, as: .sample)
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ journal: Journal) {
    let frames = journal.frames.mapValues(numbers)
    r.record(key, frames, as: frames.isEmpty ? .value : .geometry)
}

@MainActor
private func recordScroll(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let found: [[Double]] = scrollViews(window).map { scroll -> [Double] in
        let frame: [Double] = numbers(scroll.convert(scroll.bounds, to: window))
        let content: [Double] = [Double(scroll.contentSize.width), Double(scroll.contentSize.height),
                                 Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)]
        let inset = scroll.contentInset
        let adjusted = scroll.adjustedContentInset
        let insets: [Double] = [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)]
        let adjustedValues: [Double] = [Double(adjusted.top), Double(adjusted.left),
                                        Double(adjusted.bottom), Double(adjusted.right)]
        return frame + content + insets + adjustedValues
    }
    r.record(key, found, as: found.isEmpty ? .value : .geometry)
}

// Frames, the container, the colors down one column, across each thin line met on it,
// and across the middle of the named frames.
@MainActor
private func report(_ r: Recorder, _ prefix: String, _ window: UIWindow, _ journal: Journal,
                    column: Double = 250, scan: [String] = []) {
    recordFrames(r, prefix + "Frames", journal)
    recordScroll(r, prefix + "Scroll", window)
    guard let canvas = draw(window) else {
        r.record(prefix + "Drawn", false)
        return
    }
    let x = Int(column * 3)
    let down = runs(canvas.height) { canvas.at(x, $0) }
    record(r, prefix + "Column", down)
    let thin = down.filter { $0.length <= 3 }.prefix(8)
    for (index, line) in thin.enumerated() {
        record(r, prefix + "Line" + String(index), runs(canvas.width) { canvas.at($0, line.start) })
    }
    for name in scan {
        guard let frame = journal.frames[name] else { continue }
        let y = Int(frame.midY * 3)
        record(r, prefix + "Across" + name, runs(canvas.width) { canvas.at($0, y) })
    }
}

@MainActor
private func elements(_ object: NSObject, depth: Int = 0) -> [NSObject] {
    guard depth < 30 else { return [] }
    if object.isAccessibilityElement { return [object] }
    var inner: [NSObject] = []
    if let listed = object.accessibilityElements, !listed.isEmpty {
        inner = listed.compactMap { $0 as? NSObject }
    } else {
        let count = object.accessibilityElementCount()
        if count != NSNotFound && count > 0 {
            inner = (0..<count).compactMap { object.accessibilityElement(at: $0) as? NSObject }
        } else if let view = object as? UIView {
            inner = view.subviews
        }
    }
    return inner.flatMap { elements($0, depth: depth + 1) }
}

private final class Store: ObservableObject {
    @Published var names = ["alpha", "beta", "gamma"]
}

private struct Deleting: View {
    @ObservedObject var store: Store
    let journal: Journal
    var body: some View {
        List {
            ForEach(store.names, id: \.self) { name in
                Text(name).font(.custom("BIZUDGothic-Regular", fixedSize: 16))
                    .onDisappear { journal.events.append("disappear " + name) }
            }
            .onDelete { offsets in
                journal.events.append("delete " + offsets.map { String($0) }.joined(separator: ",")
                                      + " of " + String(store.names.count))
                store.names.remove(atOffsets: offsets)
            }
        }
    }
}

@MainActor
func probe_SwiftUI_ListStyling_delete_static_and_nil(_ r: Recorder) {
    let journal = Journal()
    present(List {
        Text("fixed").font(.custom("BIZUDGothic-Regular", fixedSize: 16))
        ForEach(["kept"], id: \.self) { Text($0).font(.custom("BIZUDGothic-Regular", fixedSize: 16)) }
            .onDelete(perform: nil)
        ForEach(["first"], id: \.self) { Text($0).font(.custom("BIZUDGothic-Regular", fixedSize: 16)) }
            .onDelete { journal.events.append("first " + $0.map { String($0) }.joined()) }
        ForEach(["second", "third"], id: \.self) { Text($0).font(.custom("BIZUDGothic-Regular", fixedSize: 16)) }
            .onDelete { journal.events.append("second " + $0.map { String($0) }.joined()) }
    }) { window in
        let found = elements(window)
        r.record("labels", found.map { $0.accessibilityLabel ?? "" })
        r.record("actions", found.map { ($0.accessibilityCustomActions ?? []).map { $0.name } })
        if let action = found.first(where: { $0.accessibilityLabel == "third" })?.accessibilityCustomActions?.first {
            if let handler = action.actionHandler {
                r.record("handled", handler(action))
            } else if let target = action.target as? NSObject {
                _ = target.perform(action.selector, with: action)
                r.record("performed", true)
            }
        }
        settle(window)
        r.record("events", journal.events)
    }
}
