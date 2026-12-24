// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func withFaces(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var added: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in ["BIZUDGothic-Regular", "LiberationSans"] {
        let file = name == "LiberationSans" ? "LiberationSans-Regular" : name
        var url = Bundle.main.url(forResource: file, withExtension: "ttf")
        if url == nil {
            var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
            for _ in 0..<32 {
                let candidate = directory.appendingPathComponent("conformance/fonts/" + file + ".ttf")
                if manager.fileExists(atPath: candidate.path) { url = candidate; break }
                let parent = directory.deletingLastPathComponent()
                if parent == directory { break }
                directory = parent
            }
        }
        guard let url else { r.record("testFontAvailable", false); return }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) { added.append(url) }
        guard UIFont(name: name, size: 20)?.fontName == name else {
            r.record("testFontAvailable", false); return
        }
    }
    r.record("testFontAvailable", true)
    body()
}

private func gothic(_ size: CGFloat) -> Font { .custom("BIZUDGothic-Regular", fixedSize: size) }
private func sans(_ size: CGFloat) -> Font { .custom("LiberationSans", fixedSize: size) }

// Draws the top left 240 by 120 points of the mounted content at three pixels per point and records, for
// the pixels of pure red (which only the lines the probe asked for have), their bounds in points.
@MainActor
private func redBounds<V: View>(_ r: Recorder, _ key: String, _ content: V) {
    let host = UIHostingController(rootView: content
        .environment(\.locale, Locale(identifier: "en_US"))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea())
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
    let width = 720
    let height = 360
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(key + "_bitmap", false)
        return
    }
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 3, y: -3)
    host.view.layer.render(in: context)
    let pixels = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
    var minX = width, minY = height, maxX = -1, maxY = -1
    for y in 0..<height {
        for x in 0..<width {
            let at = (y * width + x) * 4
            if pixels[at] > 200 && pixels[at + 1] < 80 && pixels[at + 2] < 80 {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
    }
    r.record(key + "_drawn", maxX >= 0)
    if maxX >= 0 {
        r.record(key + "_bounds", [Double(minX) / 3, Double(minY) / 3,
                                   Double(maxX + 1 - minX) / 3, Double(maxY + 1 - minY) / 3], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_TextModifiers_strikethrough_precedence(_ r: Recorder) {
    withFaces(r) {
    redBounds(r, "text_in_off", VStack { Text(verbatim: "MMMM").strikethrough(color: .red) }.strikethrough(false).font(sans(40)))
    redBounds(r, "off_in_view", VStack { Text(verbatim: "MMMM").strikethrough(false) }.strikethrough(color: .red).font(sans(40)))
    redBounds(r, "inner_off", VStack { Text(verbatim: "MMMM") }.strikethrough(false).strikethrough(color: .red).font(sans(40)))
    redBounds(r, "inner_on", VStack { Text(verbatim: "MMMM") }.strikethrough(color: .red).strikethrough(false).font(sans(40)))
    }
}
