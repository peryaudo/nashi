// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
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
                                 edges: [Int], xs: [Int] = [201], wait: TimeInterval = 0.01, below: Int? = nil) {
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
    var ys = heights(edges + measured)
    // Under a view ending at `below` with nothing painted after it: every fourth point to the end.
    if let below { ys = Set(ys + Array(stride(from: below + 4, to: 873, by: 4)) + [873]).sorted() }
    sample(r, label, host.view, xs: xs, ys: ys)
}

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_scrolled_text_header_across_bottom(_ r: Recorder) {
    // A pinned header of text with a background, its top at 832, at rest and after scrollTo, with
    // rows after it. The leading padding keeps the column at x 10 clear of the text.
    withFace(r) {
        for scrolled in [false, true] {
            let journal = Journal()
            let screen = ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                        if scrolled {
                            Block(journal: journal, name: "above", height: 300, color: teal)
                            Block(journal: journal, name: "mark", height: 20, color: purple).id("mark")
                            Block(journal: journal, name: "before", height: 750, color: green)
                        } else {
                            Block(journal: journal, name: "before", height: 770, color: green)
                        }
                        Section {
                            Block(journal: journal, name: "row0", height: 30, color: red)
                            Block(journal: journal, name: "row1", height: 30, color: blue)
                            Block(journal: journal, name: "rest", height: 900, color: gray)
                        } header: {
                            Text("Coffees")
                                .font(Font.custom("BIZUDGothic-Regular", fixedSize: 20))
                                .padding(.leading, 40)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 0.94, green: 0.94, blue: 0.97))
                                .measured("header", journal)
                        }
                    }
                }
                .onAppear {
                    if scrolled { proxy.scrollTo("mark", anchor: .top) }
                }
            }
            observe(r, scrolled ? "scrolled" : "rest", journal, screen, edges: [832, 852, 882],
                    xs: [201, 10, 390], wait: 0.025)
        }
        // The same header with nothing painted after it, its top at 832 and at 846, beyond 840.
        for scrolled in [false, true] {
            for top in [832, 846] {
                let journal = Journal()
                let screen = ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                            if scrolled {
                                Block(journal: journal, name: "above", height: 300, color: teal)
                                Block(journal: journal, name: "mark", height: 20, color: purple).id("mark")
                                Block(journal: journal, name: "before", height: CGFloat(top - 82), color: green)
                            } else {
                                Block(journal: journal, name: "before", height: CGFloat(top - 62), color: green)
                            }
                            Section {
                                Color.clear.frame(height: 40).measured("row0", journal)
                                Color.clear.frame(height: 900).measured("rest", journal)
                            } header: {
                                Text("Coffees")
                                    .font(Font.custom("BIZUDGothic-Regular", fixedSize: 20))
                                    .padding(.leading, 40)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(red: 0.94, green: 0.94, blue: 0.97))
                                    .measured("header", journal)
                            }
                        }
                    }
                    .onAppear {
                        if scrolled { proxy.scrollTo("mark", anchor: .top) }
                    }
                }
                let label = (scrolled ? "clearScrolled" : "clear") + String(top)
                observe(r, label, journal, screen, edges: [top, top + 20], xs: [201, 10, 390],
                        wait: 0.025, below: top + 20)
            }
        }
    }
}
