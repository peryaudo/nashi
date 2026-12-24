// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit

// Logs at launch the size and the drawn center color of `Image` by name, for the image sets of the
// app's catalog and its loose files (SwiftUI/AssetImages memo, A1-A5, A14), each file of one color, and then
// those of a found image under `resizable()`, the scaling modifiers and `interpolation(_:)` (A8, A16); `Split`
// is one red pixel beside one blue one.
private struct Frames: PreferenceKey {
    static let defaultValue: [Int: CGRect] = [:]
    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private enum Journal {
    static var frames: [Int: CGRect] = [:]
}

// A directory bundle without any image, to ask for names only the app's bundle has.
private let other: Bundle = {
    let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi-asset-images", isDirectory: true)
    try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return Bundle(url: url)!
}()

@MainActor
private func cases() -> [(label: String, image: Image, dark: Bool)] {
    var cases: [(String, Image, Bool)] = ["Tile", "Tile.png", "Once", "Twice", "Tone", "Nested", "Folder/Nested",
                                          "Space/Inner", "Inner", "Shared", "Shared.png", "loose", "loose.png",
                                          "triple", "triple@3x", "Absent", "Stencil", "Kept"].map {
        ($0, Image($0), false)
    }
    cases += [
        ("Tone dark", Image("Tone"), true),
        ("Tile nil", Image("Tile", bundle: nil), false),
        ("Tile main", Image("Tile", bundle: .main), false),
        ("Tile other", Image("Tile", bundle: other), false),
        ("Stencil original", Image("Stencil").renderingMode(.original), false),
        ("Stencil nil", Image("Stencil").renderingMode(nil), false),
        ("Kept template", Image("Kept").renderingMode(.template), false),
        ("Kept nil", Image("Kept").renderingMode(nil), false),
        ("Tile template", Image("Tile").renderingMode(.template), false),
        ("Tile nil mode", Image("Tile").renderingMode(nil), false),
    ]
    return cases
}

private let splitModes = ["bare", "none", "low", "medium", "high"]
private let scaledModes = ["resizable", "fit", "fill", "ratio", "size ratio", "plain fit"]

// A found image under the modifiers, each in a frame of 40 by 24.
private struct Scaled: View {
    let mode: String

    var body: some View {
        let tile = Image("Tile")
        switch mode {
        case "resizable": measured(tile.resizable())
        case "fit": measured(tile.resizable().scaledToFit())
        case "fill": measured(tile.resizable().scaledToFill())
        case "ratio": measured(tile.resizable().aspectRatio(2, contentMode: .fit))
        case "size ratio": measured(tile.resizable().aspectRatio(CGSize(width: 1, height: 1), contentMode: .fill))
        default: measured(tile.scaledToFit())
        }
    }

    private func measured(_ view: some View) -> some View {
        view.background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self,
                                       value: [100 + scaledModes.firstIndex(of: mode)!: proxy.frame(in: .global)])
            }
        }
    }
}

private func split(_ mode: String) -> Image {
    let image = Image("Split")
    switch mode {
    case "none": return image.interpolation(.none).resizable()
    case "low": return image.interpolation(.low).resizable()
    case "medium": return image.resizable().interpolation(.medium)
    case "high": return image.resizable().interpolation(.high)
    default: return image.resizable()
    }
}

private struct Root: View {
    var body: some View {
        let all = cases()
        HStack(spacing: 40) {
        VStack(spacing: 2) {
            ForEach(0..<all.count, id: \.self) { index in
                all[index].image
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: Frames.self, value: [index: proxy.frame(in: .global)])
                        }
                    }
                    .frame(width: 40, height: 16)
                    .environment(\.colorScheme, all[index].dark ? .dark : .light)
            }
        }
        VStack(spacing: 20) {
            ForEach(scaledModes, id: \.self) { mode in
                Scaled(mode: mode).frame(width: 40, height: 24)
            }
            ForEach(0..<splitModes.count, id: \.self) { index in
                split(splitModes[index])
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: Frames.self, value: [200 + index: proxy.frame(in: .global)])
                        }
                    }
                    .frame(width: 40, height: 24)
            }
        }
        }
        .foregroundStyle(Color(UIColor(red: 0.6, green: 0.1, blue: 0.7, alpha: 1)))
        .onPreferenceChange(Frames.self) { frames in
            MainActor.assumeIsolated { Journal.frames = frames }
        }
        .onAppear { DispatchQueue.main.async { MainActor.assumeIsolated { log() } } }
    }
}

private func points(_ value: CGFloat) -> String {
    String(format: "%.3f", Double(value))
}

// The window drawn at the screen's three pixels per point into sRGB bytes.
@MainActor
private func log() {
    guard let window = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first else {
        print("NASHI_LAUNCH: no window")
        fflush(nil)
        return
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.preferredRange = .standard
    let drawn = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let width = Int(window.bounds.width) * 3, height = Int(window.bounds.height) * 3
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(drawn.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    func color(_ x: CGFloat, _ y: CGFloat) -> [Int] {
        let offset = (Int(y * 3) * width + Int(x * 3)) * 4
        return (0..<4).map { Int(bytes[offset + $0]) }
    }
    // Sizes to a thousandth of a point, and the center color of a view that has one.
    func describe(_ label: String, _ index: Int) {
        guard let frame = Journal.frames[index] else {
            print("NASHI_LAUNCH: \(label): no frame")
            return
        }
        var line = "\(label): size=\(points(frame.width))x\(points(frame.height))"
        if frame.width >= 1 && frame.height >= 1 {
            line += " color=" + color(frame.midX, frame.midY).map(String.init).joined(separator: ",")
        }
        print("NASHI_LAUNCH: \(line)")
    }
    for (index, item) in cases().enumerated() { describe(item.label, index) }
    for (index, mode) in scaledModes.enumerated() { describe("Tile \(mode)", 100 + index) }
    // Red and blue at places across the enlarged pair, in tens, so that a rounding of one level does not show.
    for (index, mode) in splitModes.enumerated() {
        guard let frame = Journal.frames[200 + index] else {
            print("NASHI_LAUNCH: Split \(mode): no frame")
            continue
        }
        let samples = [47, 59, 71].map { (pixel: CGFloat) -> String in
            let at = color(frame.minX + (pixel + 0.5) / 3, frame.midY)
            return "\((at[0] + 5) / 10),\((at[2] + 5) / 10)"
        }
        print("NASHI_LAUNCH: Split \(mode): size=\(points(frame.width))x\(points(frame.height)) "
            + "across=\(samples.joined(separator: " "))")
    }
    print("NASHI_LAUNCH_ACTIVE")
    fflush(nil)
}

@main
struct AssetImagesApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
