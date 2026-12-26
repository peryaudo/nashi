// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private let columns = [2, 40, 70, 90, 100, 106, 108, 109, 110, 111, 114, 120, 125, 135, 160]

/// Premultiplied RGBA at `columns` of the middle row of a 320 by 240 picture with the view in the middle.
@MainActor
private func row<V: View>(_ content: V) -> [[Int]] {
    let size = CGSize(width: 320, height: 240)
    let host = UIHostingController(rootView: content
        .frame(width: size.width, height: size.height)
        .ignoresSafeArea())
    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    window.overrideUserInterfaceStyle = .light
    window.backgroundColor = .clear
    window.rootViewController = host
    host.view.backgroundColor = .clear
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()

    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let drawn = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return [] }
    context.setBlendMode(.copy)
    context.draw(drawn, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = columns.map { x -> [Int] in
        let offset = (height / 2) * context.bytesPerRow + x * 4
        return (0..<4).map { Int(bytes[offset + $0]) }
    }
    withExtendedLifetime(context) {}
    return values
}

@MainActor
private var word: some View {
    Text("HHHH")
        .font(.custom("LiberationSans-Bold", fixedSize: 36))
        .foregroundColor(Color(.sRGB, red: 0.1, green: 0.55, blue: 0.6, opacity: 1))
        .frame(width: 100, height: 60)
}

private func fontURL() -> URL? {
    if let url = Bundle.main.url(forResource: "LiberationSans-Bold", withExtension: "ttf") { return url }
    var directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
    for _ in 0..<32 {
        let candidate = directory.appendingPathComponent("conformance/fonts/LiberationSans-Bold.ttf")
        if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
        let parent = directory.deletingLastPathComponent()
        if parent == directory { break }
        directory = parent
    }
    return nil
}

@MainActor
func probe_SwiftUI_ViewBlur_text_radii(_ r: Recorder) {
    guard let url = fontURL() else { r.record("testFontAvailable", false); return }
    let added = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer { if added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) } }
    let available = UIFont(name: "LiberationSans-Bold", size: 36)?.fontName == "LiberationSans-Bold"
    r.record("testFontAvailable", available)
    guard available else { return }
    r.record("columns", columns)
    r.record("radius3Transparent", row(word.blur(radius: 3, opaque: false)))
    r.record("radius20Transparent", row(word.blur(radius: 20, opaque: false)))
    r.record("radius60Transparent", row(word.blur(radius: 60, opaque: false)))
    r.record("radius3Opaque", row(word.blur(radius: 3, opaque: true)))
    r.record("radius20Opaque", row(word.blur(radius: 20, opaque: true)))
    r.record("radius60Opaque", row(word.blur(radius: 60, opaque: true)))
}
