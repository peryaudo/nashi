// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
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

private struct Counted<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, label: String = "initial",
                              journal: Journal = Journal(), advance: Bool = false,
                              resize: CGSize? = nil, fit: CGSize? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root", content: root)
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        r.record(phase + "Counts", journal.counts)
        if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
        else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture(label)
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record(label + "Fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    if advance {
        journal.advance?()
        capture(label + "Changed")
        journal.advance?()
        capture(label + "Again")
    }
    if let resize {
        window.frame.size = resize
        capture(label + "Resized")
    }
}

private func bitmap(_ width: Int = 70, _ height: Int = 40, scale: CGFloat = 1,
                    orientation: UIImage.Orientation = .up, variant: Bool = false) -> UIImage {
    let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255],
                              [40, 70, 220, 255], variant ? [90, 50, 10, 255] : [180, 100, 20, 255]]
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            bytes += colors[(y < height / 2 ? 0 : 2) + (x < width / 2 ? 0 : 1)]
        }
    }
    let cg = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                     bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                     bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                     provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                     shouldInterpolate: false, intent: .defaultIntent)!
    return UIImage(cgImage: cg, scale: scale, orientation: orientation)
}

private struct Root: View {
    let journal: Journal
    @State private var step = 0
    private let initial = bitmap()
    private let replacement = bitmap(variant: true)
    private let larger = bitmap(90, 50)
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { step += 1 }
        return Counted(journal: journal, name: "child", content:
            Image(uiImage: step == 0 ? initial : step == 1 ? replacement : larger))
            .measured("image")
    }
}

@MainActor
func probe_SwiftUI_Controls_image_replacement(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal, advance: true)
}
