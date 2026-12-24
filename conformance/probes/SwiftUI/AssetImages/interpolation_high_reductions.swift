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
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [String], frames: [String: [Double]], points: [(Double, Double)]) {
    let scale = 3
    let format = UIGraphicsImageRendererFormat()
    format.scale = CGFloat(scale)
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * scale
    let height = Int(size.height) * scale
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for name in cells {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let values = points.map { fx, fy -> [Double] in
            let x = Int(((frame[0] + fx * frame[2]) * Double(scale)).rounded(.down))
            let y = Int(((frame[1] + fy * frame[3]) * Double(scale)).rounded(.down))
            guard x >= 0, x < width, y >= 0, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label + "Samples_" + name, values, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              cells: [String] = [], points: [(Double, Double)] = [], steps: Int = 0,
                              dark: Bool = false, fit: CGSize? = nil) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let label = "step" + String(step)
        r.record(label + "Frames", journal.frames, as: .geometry)
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !cells.isEmpty {
            capturePixels(r, label, host.view, cells: cells, frames: journal.frames, points: points)
        }
    }
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record("fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
}

private func gray(_ side: Int, _ value: (Int, Int) -> UInt8) -> Image {
    var bytes = [UInt8]()
    for y in 0..<side {
        for x in 0..<side {
            let v = value(x, y)
            bytes += [v, v, v, 255]
        }
    }
    let cg = CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side * 4,
                     space: CGColorSpace(name: CGColorSpace.sRGB)!,
                     bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                     provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                     shouldInterpolate: true, intent: .defaultIntent)!
    return Image(uiImage: UIImage(cgImage: cg, scale: 1, orientation: .up))
}

private struct Cell {
    let name: String
    let image: Image
    let pixels: Int
}

// Lay the cells out from a whole point, then sample each device pixel along the middle row or column.
@MainActor
private func observeReductions(_ r: Recorder, _ cells: [Cell], vertical: Set<String> = []) {
    let journal = Journal()
    let root = VStack(alignment: .leading, spacing: 4) {
        ForEach(0..<cells.count, id: \.self) { index in
            cells[index].image.resizable()
                .frame(width: CGFloat(cells[index].pixels) / 3, height: CGFloat(cells[index].pixels) / 3)
                .measured(cells[index].name)
        }
    }.frame(width: 300, height: 600, alignment: .topLeading)
    let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record("frames", journal.frames, as: .geometry)
    // One drawing of the window at its three device pixels per point serves every cell.
    let scale = 3
    let format = UIGraphicsImageRendererFormat()
    format.scale = CGFloat(scale)
    format.opaque = false
    format.preferredRange = .standard
    let size = host.view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * scale
    let height = Int(size.height) * scale
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("pixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for cell in cells {
        guard let frame = journal.frames[cell.name] else {
            r.record("missing_" + cell.name, true)
            continue
        }
        let values = (0..<cell.pixels).map { step -> [Double] in
            let along = (Double(step) + 0.5) / Double(cell.pixels)
            let turned = vertical.contains(cell.name)
            let x = Int(((frame[0] + (turned ? 0.5 : along) * frame[2]) * Double(scale)).rounded(.down))
            let y = Int(((frame[1] + (turned ? along : 0.5) * frame[3]) * Double(scale)).rounded(.down))
            guard x >= 0, x < width, y >= 0, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record("rowSamples_" + cell.name, values, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
func probe_SwiftUI_AssetImages_interpolation_high_reductions(_ r: Recorder) {
    var cells: [Cell] = []
    for (pixels, positions) in [(21, [28, 29, 30, 31]), (30, [30, 31]), (6, [25, 30, 35])] {
        for position in positions {
            cells.append(Cell(name: "bar\(position)to\(pixels)",
                              image: gray(60) { x, _ in x == position ? 255 : 0 }.interpolation(.high), pixels: pixels))
        }
        cells.append(Cell(name: "stepTo\(pixels)",
                          image: gray(60) { x, _ in x >= 30 ? 255 : 0 }.interpolation(.high), pixels: pixels))
    }
    // Further factors, with several bars far enough apart not to meet, so each row shows several phases.
    for pixels in [54, 48, 40, 36, 24, 18, 15, 12, 10] {
        for (tag, positions) in [("threeBars", [10, 31, 52]), ("twoBars", [17, 38])] {
            cells.append(Cell(name: "\(tag)To\(pixels)",
                              image: gray(60) { x, _ in positions.contains(x) ? 255 : 0 }.interpolation(.high),
                              pixels: pixels))
        }
        cells.append(Cell(name: "stepTo\(pixels)",
                          image: gray(60) { x, _ in x >= 30 ? 255 : 0 }.interpolation(.high), pixels: pixels))
    }
    cells.append(Cell(name: "lyingBarTo21", image: gray(60) { _, y in y == 30 ? 255 : 0 }.interpolation(.high),
                      pixels: 21))
    observeReductions(r, cells, vertical: ["lyingBarTo21"])
}
