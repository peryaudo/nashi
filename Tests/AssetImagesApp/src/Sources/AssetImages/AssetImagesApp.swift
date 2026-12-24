// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit

// Logs at launch the size and the drawn center color of `Image` by name, for the image sets of the
// app's catalog and its loose files (SwiftUI/AssetImages memo, A1-A5, A14). Each file is one color.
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

private struct Root: View {
    var body: some View {
        let all = cases()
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
        .foregroundStyle(Color(UIColor(red: 0.6, green: 0.1, blue: 0.7, alpha: 1)))
        .onPreferenceChange(Frames.self) { frames in
            MainActor.assumeIsolated { Journal.frames = frames }
        }
        .onAppear { DispatchQueue.main.async { MainActor.assumeIsolated { log() } } }
    }
}

// The window drawn at one pixel per point into sRGB bytes.
@MainActor
private func log() {
    guard let window = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first else {
        print("NASHI_LAUNCH: no window")
        fflush(nil)
        return
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.preferredRange = .standard
    let drawn = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let width = Int(window.bounds.width), height = Int(window.bounds.height)
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(drawn.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    for (index, item) in cases().enumerated() {
        guard let frame = Journal.frames[index] else {
            print("NASHI_LAUNCH: \(item.label): no frame")
            continue
        }
        var line = "\(item.label): size=\(Double(frame.width))x\(Double(frame.height))"
        if frame.width >= 1 && frame.height >= 1 {
            let offset = (Int(frame.midY) * width + Int(frame.midX)) * 4
            line += " color=" + (0..<4).map { String(bytes[offset + $0]) }.joined(separator: ",")
        }
        print("NASHI_LAUNCH: \(line)")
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
