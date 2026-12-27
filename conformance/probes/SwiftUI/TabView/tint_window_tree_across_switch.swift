// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var appeared: [String] = []
    var selection = 0
    var select: ((Int) -> Void)?
}

private struct Root: View {
    let journal: Journal
    @State private var selection = 1

    var body: some View {
        journal.select = { selection = $0 }
        journal.selection = selection
        return TabView(selection: $selection) {
            Tab("First", systemImage: "star", value: 1) {
                Color.clear.onAppear { journal.appeared.append("First") }
            }
            Tab("Second", systemImage: "gear", value: 2) {
                Color.clear.onAppear { journal.appeared.append("Second") }
            }
        }
        .tint(Color(.sRGB, red: 0.55, green: 0.3, blue: 0.05, opacity: 1))
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func components(_ color: UIColor?, _ view: UIView) -> [Double] {
    guard let color else { return [] }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    guard color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
        return []
    }
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

private func isTabBar(_ view: UIView) -> Bool {
    var mirror: Mirror? = Mirror(reflecting: view)
    while let current = mirror {
        if String(describing: current.subjectType) == "UITabBar" { return true }
        mirror = current.superclassMirror
    }
    return false
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { subtree($0) }
}

// The pixel farthest from the box's top leading corner, in a drawing of the window at three pixels per point.
private func ink(_ rect: CGRect, _ bytes: [UInt8], _ width: Int, _ height: Int, _ stride: Int,
                 _ top: CGFloat) -> [Double] {
    let left = max(Int(rect.minX * 3), 0), right = min(Int(rect.maxX * 3), width)
    let upper = max(Int((rect.minY - top) * 3), 0), lower = min(Int((rect.maxY - top) * 3), height)
    guard left < right, upper < lower else { return [] }
    let corner = upper * stride + left * 4
    var best = (score: -1, offset: corner)
    for y in upper..<lower {
        for x in left..<right {
            let offset = y * stride + x * 4
            let score = (0..<3).reduce(0) { $0 + abs(Int(bytes[offset + $1]) - Int(bytes[corner + $1])) }
            if score > best.score { best = (score, offset) }
        }
    }
    return (0..<4).map { Double(bytes[best.offset + $0]) / 255 }
}

// The color drawn in each box of the window's lowest 130 points.
@MainActor
private func inks(_ rects: [CGRect], _ window: UIWindow) -> [[Double]] {
    let top = window.bounds.height - 130
    let size = CGSize(width: window.bounds.width, height: 130)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = true
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds.offsetBy(dx: 0, dy: -top), afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return [] }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let stride = context.bytesPerRow
    let pointer = data.assumingMemoryBound(to: UInt8.self)
    let bytes = Array(UnsafeBufferPointer(start: pointer, count: stride * height))
    withExtendedLifetime(context) {}
    return rects.map { ink($0, bytes, width, height, stride, top) }
}

// The titles and pictures of the bar's items, from the leading edge. The contents draw neither.
@MainActor
private func captureItems(_ r: Recorder, _ phase: String, _ window: UIWindow) {
    let shown = subtree(window).filter { !$0.isHidden && $0.alpha >= 0.01 }
    func frame(_ view: UIView) -> CGRect { view.convert(view.bounds, to: window) }
    var titles: [String: CGRect] = [:]
    var pictures: [Int: CGRect] = [:]
    for view in shown {
        let rect = frame(view)
        guard rect.midY > window.bounds.height - 130 else { continue }
        if let label = view as? UILabel, let text = label.text, !text.isEmpty {
            titles[text] = rect
        }
        if let picture = view as? UIImageView, picture.image != nil, rect.width < 60, rect.height < 60 {
            pictures[Int((rect.midX / 20).rounded())] = rect
        }
    }
    let names = titles.keys.sorted { (titles[$0]!.midX, $0) < (titles[$1]!.midX, $1) }
    let titleFrames = names.map { titles[$0]! }
    let pictureFrames = pictures.keys.sorted().map { pictures[$0]! }
    r.record(phase + "Titles", names)
    r.record(phase + "PictureCount", pictureFrames.count)
    let titleInks = inks(titleFrames, window)
    r.record(phase + "TitleInks", titleInks, as: titleInks.isEmpty ? .value : .sample)
    let pictureInks = inks(pictureFrames, window)
    r.record(phase + "PictureInks", pictureInks, as: pictureInks.isEmpty ? .value : .sample)
}

@MainActor
private func capture(_ r: Recorder, _ phase: String, _ journal: Journal, _ window: UIWindow) {
    let bars = subtree(window).filter(isTabBar)
    r.record(phase + "BarCount", bars.count)
    if let bar = bars.first {
        r.record(phase + "BarFrame", numbers(bar.convert(bar.bounds, to: window)), as: .geometry)
        r.record(phase + "BarHidden", bar.isHidden)
        r.record(phase + "BarAlpha", Double(bar.alpha))
        r.record(phase + "BarOpacity", Double(bar.layer.opacity))
        r.record(phase + "BarTint", components(bar.tintColor, bar), as: .color)
        r.record(phase + "BarBackgroundColor", components(bar.backgroundColor, bar))
        // The distinct frames, with alpha and hiding, of the views inside the bar that are as wide as it.
        var backgrounds: [String: [Double]] = [:]
        for view in subtree(bar).dropFirst() where abs(view.bounds.width - bar.bounds.width) < 0.5 {
            let rect = numbers(view.convert(view.bounds, to: window))
            let row = rect + [Double(view.alpha), view.isHidden ? 1 : 0]
            backgrounds[row.map { String(Int(($0 * 100).rounded())) }.joined(separator: ",")] = row
        }
        let rows = backgrounds.keys.sorted().compactMap { backgrounds[$0] }
        r.record(phase + "BarBackgrounds", rows, as: rows.isEmpty ? .value : .geometry)
    }
    captureItems(r, phase, window)
    r.record(phase + "Selection", journal.selection)
    r.record(phase + "Appeared", journal.appeared)
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

@MainActor
func probe_SwiftUI_TabView_tint_window_tree_across_switch(_ r: Recorder) {
    let journal = Journal()
    let controller = UIHostingController(rootView: Root(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.select = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)

    let insets = window.safeAreaInsets
    r.record("windowSize", [Double(window.bounds.width), Double(window.bounds.height)], as: .geometry)
    r.record("windowInsets", [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)],
             as: .geometry)
    capture(r, "before", journal, window)
    journal.select?(2)
    settle(window)
    capture(r, "after", journal, window)
}
