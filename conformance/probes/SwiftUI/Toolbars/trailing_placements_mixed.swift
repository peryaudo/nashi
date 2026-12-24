// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var insets: [String: [Double]] = [:]
    var gone: Set<String> = []
    var counts: [String: Int] = [:]
    var actions: [String: () -> Void] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let inset = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            let _ = journal.insets[name] = [Double(inset.top), Double(inset.leading), Double(inset.bottom), Double(inset.trailing)]
            Color.clear
        }
    }
}

// A bar item of a known size. No system font takes part in its width.
private struct Item: View {
    let journal: Journal
    let name: String
    var width: CGFloat = 30
    var height: CGFloat = 20
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.green
            .frame(width: width, height: height)
            .background { Marker(journal: journal, name: name) }
            .accessibilityLabel(name)
            .onAppear { journal.gone.remove(name) }
            .onDisappear { journal.gone.insert(name) }
    }
}

// An item of any width the bar offers.
private struct Stretch: View {
    let journal: Journal
    let name: String
    var body: some View {
        Color.green
            .frame(maxWidth: .infinity)
            .frame(height: 20)
            .background { Marker(journal: journal, name: name) }
    }
}

// The screen below the bar. Its name starts with "content".
private struct Fill: View {
    let journal: Journal
    var name = "content"
    var body: some View {
        Color(.sRGB, red: 1, green: 0, blue: 0)
            .background { Marker(journal: journal, name: name) }
    }
}

// The same colour under the bars too, so that a shape in the bar can be told from it.
private struct Backdrop: View {
    let journal: Journal
    var name = "content"
    var body: some View {
        Color(.sRGB, red: 1, green: 0, blue: 0)
            .ignoresSafeArea()
            .background { Marker(journal: journal, name: name) }
    }
}

private func coordinates(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
}

@MainActor
private func mount<V: View>(_ root: V, _ body: (UIWindow, UIViewController) -> Void) {
    let controller = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.endEditing(true)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    body(window, controller)
}

private struct Bar {
    let kind: String
    let flagged: Bool
    let shown: Bool
    let frame: [Double]
}

// By reflected name, so that no type has to be named for it.
@MainActor
private func isToolbar(_ view: UIView) -> Bool {
    var mirror: Mirror? = Mirror(reflecting: view)
    while let current = mirror {
        if String(describing: current.subjectType) == "UIToolbar" { return true }
        mirror = current.superclassMirror
    }
    return false
}

@MainActor
private func bars(_ view: UIView, _ window: UIWindow, _ visible: Bool = true) -> [Bar] {
    let here = visible && !view.isHidden && view.alpha > 0.01
    var kind: String?
    if view is UINavigationBar { kind = "navigation" }
    if isToolbar(view) { kind = "toolbar" }
    var found: [Bar] = []
    if let kind {
        found.append(Bar(kind: kind, flagged: view.isHidden, shown: here,
                         frame: coordinates(view.convert(view.bounds, to: window))))
    }
    return found + view.subviews.flatMap { bars($0, window, here) }
}

@MainActor
private func navigationControllers(_ controller: UIViewController) -> [UINavigationController] {
    let own = (controller as? UINavigationController).map { [$0] } ?? []
    let presented = controller.presentedViewController.map { navigationControllers($0) } ?? []
    return own + controller.children.flatMap { navigationControllers($0) } + presented
}

@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ window: UIWindow) {
    let frames = journal.frames.filter { !journal.gone.contains($0.key) }
    r.record(phase + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
    let order = frames.filter { !$0.key.hasPrefix("content") }
        .sorted { ($0.value[0], $0.value[1], $0.key) < ($1.value[0], $1.value[1], $1.key) }
        .map { $0.key }
    r.record(phase + "Order", order)
    let insets = journal.insets.filter { $0.key.hasPrefix("content") && !journal.gone.contains($0.key) }
    r.record(phase + "ContentInsets", insets, as: insets.isEmpty ? .value : .geometry)
    let found = bars(window, window).sorted { ($0.kind, $0.frame[1]) < ($1.kind, $1.frame[1]) }
    r.record(phase + "Bars", found.map { $0.kind + ($0.flagged ? " isHidden" : "") + ($0.shown ? " shown" : " not shown") })
    let shownFrames = found.filter { $0.shown }.map { $0.frame }
    r.record(phase + "BarFrames", shownFrames, as: shownFrames.isEmpty ? .value : .geometry)
    if let root = window.rootViewController {
        r.record(phase + "NavigationBarHidden", navigationControllers(root).map { $0.isNavigationBarHidden })
    }
}

@MainActor
private func labels(_ view: UIView) -> [UILabel] {
    if view.isHidden || view.alpha < 0.01 { return [] }
    let own = (view as? UILabel).map { [$0] } ?? []
    return own + view.subviews.flatMap { labels($0) }
}

// Titles of the bar. A title's width is the system font's, so a centred one records only that it is centred.
@MainActor
private func recordTitles(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    let found = labels(window).map { label -> (String, CGRect) in
        (label.text ?? "", label.convert(label.bounds, to: window))
    }.filter { !$0.0.isEmpty }.sorted { ($0.1.minY, $0.0) < ($1.1.minY, $1.0) }
    r.record(phase + "Titles", found.map { $0.0 })
    let rows = found.map { [Double($0.1.midY), Double($0.1.height)] }
    r.record(phase + "TitleRows", rows, as: rows.isEmpty ? .value : .geometry)
    let centred = found.map { abs($0.1.midX - window.bounds.midX) < 1 }
    r.record(phase + "TitleCentred", centred)
    let edges = found.filter { abs($0.1.midX - window.bounds.midX) >= 1 }.map { Double($0.1.minX) }
    r.record(phase + "TitleLeadingEdges", edges, as: edges.isEmpty ? .value : .geometry)
}

/// The window drawn at three pixels per point, as sRGB bytes.
private struct Drawing {
    static let scale = 3
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = CGFloat(Drawing.scale)
        format.opaque = false
        format.preferredRange = .standard
        let size = window.bounds.size
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * Drawing.scale
        let height = Int(size.height) * Drawing.scale
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    func color(_ x: Double, _ y: Double) -> [Double] {
        let column = min(max(Int(x * Double(Drawing.scale)), 0), width - 1)
        let row = min(max(Int(y * Double(Drawing.scale)), 0), height - 1)
        let offset = row * rowBytes + column * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }
}

private func differs(_ color: [Double]) -> Bool {
    abs(color[0] - 1) + abs(color[1]) + abs(color[2]) > 0.15
}

// Runs of whole points along a line that are not the backdrop's colour, gaps of one point closed.
private func runs(_ range: ClosedRange<Int>, _ test: (Int) -> Bool) -> [[Double]] {
    var found: [[Int]] = []
    for point in range where test(point) {
        if let last = found.last, point - last[1] <= 2 {
            found[found.count - 1][1] = point
        } else {
            found.append([point, point])
        }
    }
    return found.map { [Double($0[0]), Double($0[1])] }
}

private func kindOfColor(_ color: [Double]) -> String {
    if !differs(color) { return "backdrop" }
    if color[0] > 0.85 && color[1] > 0.85 && color[2] > 0.85 { return "light" }
    if color[2] > 0.7 && color[0] < 0.4 { return "blue" }
    if color[1] > 0.6 && color[0] < 0.4 { return "green" }
    return "other"
}

// The shapes crossed by a row of the bar: where each starts and ends, how high its middle reaches, and
// the kind of colour just inside its leading end.
@MainActor
private func recordShapes(_ r: Recorder, _ phase: String, _ window: UIWindow, row: Double) {
    guard let drawing = Drawing(window) else {
        r.record(phase + "DrawingAvailable", false)
        return
    }
    let across = runs(0...401) { differs(drawing.color(Double($0) + 0.5, row)) }
    r.record(phase + "ShapeSpans", across, as: across.isEmpty ? .value : .geometry)
    let heights = across.map { span -> [[Double]] in
        let middle = (span[0] + span[1]) / 2
        return runs(Int(row) - 34...Int(row) + 40) { differs(drawing.color(middle + 0.5, Double($0) + 0.5)) }
    }
    r.record(phase + "ShapeHeights", heights, as: heights.isEmpty ? .value : .geometry)
    r.record(phase + "ShapeFills", across.map { kindOfColor(drawing.color(min($0[0] + 6.5, $0[1]), row)) })
}

@MainActor
private func recordSamples(_ r: Recorder, _ phase: String, _ window: UIWindow, _ points: [(Double, Double)]) {
    guard let drawing = Drawing(window) else {
        r.record(phase + "DrawingAvailable", false)
        return
    }
    r.record(phase + "Samples", points.map { drawing.color($0.0, $0.1) }, as: .sample)
}

@MainActor
private func scrollViews(_ view: UIView) -> [UIScrollView] {
    let own = (view as? UIScrollView).map { [$0] } ?? []
    return own + view.subviews.flatMap { scrollViews($0) }
}

@MainActor
private func scroll(_ window: UIWindow, by distance: CGFloat) {
    for view in scrollViews(window) {
        view.setContentOffset(CGPoint(x: 0, y: view.contentOffset.y + distance), animated: false)
    }
    settle(window)
}

private struct Stack<Root: View, Destination: View>: View {
    let journal: Journal
    @ViewBuilder let root: () -> Root
    @ViewBuilder let destination: (Int) -> Destination
    @State private var path: [Int] = []

    var body: some View {
        journal.actions["push"] = { path.append(path.count + 1) }
        journal.actions["pop"] = { if !path.isEmpty { path.removeLast() } }
        return NavigationStack(path: $path) {
            root().navigationDestination(for: Int.self) { destination($0) }
        }
    }
}

private struct Presenter<Sheet: View>: View {
    let journal: Journal
    @ViewBuilder let sheet: () -> Sheet
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        journal.actions["dismiss"] = { shown = false }
        return Color.white.sheet(isPresented: $shown) { sheet() }
    }
}

private struct Toggled<Content: View>: View {
    let journal: Journal
    @ViewBuilder let content: (Bool) -> Content
    @State private var on = false

    var body: some View {
        journal.actions["toggle"] = { on.toggle() }
        return content(on)
    }
}

@MainActor
func probe_SwiftUI_Toolbars_trailing_placements_mixed(_ r: Recorder) {
    do {
        let journal = Journal()
        mount(NavigationStack {
            Backdrop(journal: journal)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Item(journal: journal, name: "trailing", width: 20, height: 20) }
                    ToolbarItem(placement: .automatic) { Item(journal: journal, name: "automatic", width: 24, height: 20) }
                    ToolbarItem(placement: .destructiveAction) { Item(journal: journal, name: "destructive", width: 28, height: 20) }
                    ToolbarItem(placement: .confirmationAction) { Item(journal: journal, name: "confirmation", width: 32, height: 20) }
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primary", width: 36, height: 20) }
                }
        }) { window, _ in
            capture(r, "mounted", journal, window)
            recordShapes(r, "mounted", window, row: 84)
        }
    }
    do {
        let journal = Journal()
        mount(NavigationStack {
            Backdrop(journal: journal)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primary", width: 36, height: 20) }
                    ToolbarItem(placement: .confirmationAction) { Item(journal: journal, name: "confirmation", width: 32, height: 20) }
                    ToolbarItem(placement: .destructiveAction) { Item(journal: journal, name: "destructive", width: 28, height: 20) }
                    ToolbarItem(placement: .automatic) { Item(journal: journal, name: "automatic", width: 24, height: 20) }
                    ToolbarItem(placement: .topBarTrailing) { Item(journal: journal, name: "trailing", width: 20, height: 20) }
                }
        }) { window, _ in
            capture(r, "reversed", journal, window)
        }
    }
    do {
        let journal = Journal()
        mount(NavigationStack {
            Backdrop(journal: journal)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Item(journal: journal, name: "trailingOne", width: 20, height: 20) }
                    ToolbarItem(placement: .automatic) { Item(journal: journal, name: "automaticOne", width: 21, height: 20) }
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primaryOne", width: 22, height: 20) }
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primaryTwo", width: 28, height: 20) }
                    ToolbarItem(placement: .automatic) { Item(journal: journal, name: "automaticTwo", width: 27, height: 20) }
                    ToolbarItem(placement: .topBarTrailing) { Item(journal: journal, name: "trailingTwo", width: 26, height: 20) }
                }
        }) { window, _ in
            capture(r, "doubledFirst", journal, window)
        }
    }
    do {
        let journal = Journal()
        mount(NavigationStack {
            Backdrop(journal: journal)
                .toolbar {
                    ToolbarItem(placement: .destructiveAction) { Item(journal: journal, name: "destructiveOne", width: 20, height: 20) }
                    ToolbarItem(placement: .confirmationAction) { Item(journal: journal, name: "confirmationOne", width: 21, height: 20) }
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primaryOne", width: 22, height: 20) }
                    ToolbarItem(placement: .primaryAction) { Item(journal: journal, name: "primaryTwo", width: 28, height: 20) }
                    ToolbarItem(placement: .confirmationAction) { Item(journal: journal, name: "confirmationTwo", width: 27, height: 20) }
                    ToolbarItem(placement: .destructiveAction) { Item(journal: journal, name: "destructiveTwo", width: 26, height: 20) }
                }
        }) { window, _ in
            capture(r, "doubledSecond", journal, window)
        }
    }
}
