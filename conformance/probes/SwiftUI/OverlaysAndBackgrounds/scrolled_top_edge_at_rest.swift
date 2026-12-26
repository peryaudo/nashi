// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: 1))
}

private let red = paint(0.8, 0.1, 0.1)
private let blue = paint(0.1, 0.2, 0.8)
private let green = paint(0.1, 0.7, 0.1)
private let gray = paint(0.5, 0.5, 0.5)
private let purple = paint(0.6, 0.1, 0.7)
private let teal = paint(0.1, 0.6, 0.6)
private let orange = paint(0.9, 0.6, 0.1)

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
            .onDisappear { journal.frames[name] = nil }
    }
}

// A clear view of a given height with a style background that keeps the default safe area edges.
private struct Block: View {
    let journal: Journal
    let name: String
    let height: CGFloat
    let color: Color
    var edges: Edge.Set = .all
    var width: CGFloat? = nil

    var body: some View {
        Color.clear.frame(width: width, height: height)
            .background(color, ignoresSafeAreaEdges: edges)
            .measured(name, journal)
    }
}

// Heights to sample: fixed places around the safe area's edges and both sides of every expected or
// measured edge, each at least 4 points from all of them.
private func heights(_ edges: [Int]) -> [Int] {
    let all = edges + [0, 62, 840, 874]
    let candidates = [20, 50, 74, 835, 845, 855, 866, 870] + all.flatMap { [$0 - 6, $0 + 6] }
    let kept = candidates.filter { y in y >= 0 && y < 874 && all.allSatisfy { abs(y - $0) >= 4 } }
    return Set(kept).sorted()
}

@MainActor
private func sample(_ r: Recorder, _ label: String, _ view: UIView, xs: [Int], ys: [Int]) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    r.record(label + "Heights", ys)
    for x in xs {
        let values = ys.map { y -> [Double] in
            guard x >= 0, x < width, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label + "Column" + String(x), values, as: .sample)
    }
    withExtendedLifetime(context) {}
}

// Shows the root in a window of its own, without animations, then records the frames of the marked
// views that reach into the screen and the colors in columns of the window.
@MainActor
private func observe<Root: View>(_ r: Recorder, _ label: String, _ journal: Journal, _ root: Root,
                                 edges: [Int], xs: [Int] = [201], wait: TimeInterval = 0.01) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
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
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: wait)
    window.layoutIfNeeded()
    var frames: [String: [Double]] = [:]
    for (name, rect) in journal.frames where rect.maxY > 0 && rect.minY < 874 {
        frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }
    r.record(label + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
    let measured = frames.values.flatMap { [Int($0[1].rounded()), Int(($0[1] + $0[3]).rounded())] }
    sample(r, label, host.view, xs: xs, ys: heights(edges + measured))
}

private enum Container: String {
    case stack, lazy, unpinned, pinned
}

// The views before, the view under test and the views after, in one of the containers. In the two
// header containers the view under test is the header of a section that holds the views after it.
private struct Screen<Before: View, Tested: View, After: View>: View {
    let container: Container
    var target: String? = nil
    var anchor: UnitPoint = .top
    @ViewBuilder let before: Before
    @ViewBuilder let tested: Tested
    @ViewBuilder let after: After

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                switch container {
                case .stack:
                    VStack(spacing: 0) { before; tested; after }
                case .lazy:
                    LazyVStack(spacing: 0) { before; tested; after }
                case .unpinned, .pinned:
                    LazyVStack(spacing: 0, pinnedViews: container == .pinned ? [.sectionHeaders] : []) {
                        before
                        Section { after } header: { tested }
                    }
                }
            }
            .onAppear {
                if let target { proxy.scrollTo(target, anchor: anchor) }
            }
        }
    }
}

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_scrolled_top_edge_at_rest(_ r: Recorder) {
    // Red starting at 62 and at 72, 40 and 20 high, in the four containers.
    let containers: [Container] = [.stack, .lazy, .unpinned, .pinned]
    for container in containers {
        for height in [40, 20] {
            for gap in [0, 10] {
                let journal = Journal()
                let top = 62 + gap
                let screen = Screen(container: container) {
                    if gap > 0 {
                        Block(journal: journal, name: "before", height: CGFloat(gap), color: green)
                    }
                } tested: {
                    Block(journal: journal, name: "tested", height: CGFloat(height), color: red)
                } after: {
                    Block(journal: journal, name: "after", height: 40, color: blue)
                    Block(journal: journal, name: "rest", height: 900, color: gray)
                }
                let label = container.rawValue + String(height) + "Gap" + String(gap)
                observe(r, label, journal, screen, edges: [top, top + height, top + height + 40])
            }
        }
    }
}
