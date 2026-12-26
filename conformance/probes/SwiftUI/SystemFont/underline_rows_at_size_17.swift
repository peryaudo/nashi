// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: CGRect] = [:] }

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

// Draws the top left 240 by 80 points at three pixels per point, the glyphs clear, and records the first and
// last pixel rows of pure red, counted from the text's top and from its baseline.
@MainActor
func probe_SwiftUI_SystemFont_underline_rows_at_size_17(_ r: Recorder) {
    let journal = Journal()
    let content = HStack(alignment: .firstTextBaseline, spacing: 0) {
        Color.clear.frame(width: 1, height: 1).measured("base")
        Text(verbatim: "MMMM").padding(0).underline(true, color: .red).measured("text")
    }
    .font(.system(size: 17))
    .foregroundStyle(Color.clear)
    let host = UIHostingController(rootView: content
        .environment(\.locale, Locale(identifier: "en_US"))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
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
    let height = 240
    guard let base = journal.frames["base"], let text = journal.frames["text"],
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("measured", false)
        return
    }
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 3, y: -3)
    host.view.layer.render(in: context)
    let pixels = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
    var rows: [Int] = []
    for y in 0..<height {
        for x in 0..<width {
            let at = (y * width + x) * 4
            if pixels[at] > 127 && pixels[at + 1] < 80 && pixels[at + 2] < 80 {
                rows.append(y)
                break
            }
        }
    }
    r.record("textTopHeightAndBaseline", [Double(text.minY), Double(text.height), Double(base.maxY - text.minY)],
             as: .geometry)
    r.record("drawn", !rows.isEmpty)
    if let first = rows.first, let last = rows.last {
        let top = Int((text.minY * 3).rounded())
        let baseline = Int((base.maxY * 3).rounded())
        r.record("rowsFromTop", [first - top, last - top])
        r.record("rowsFromBaseline", [first - baseline, last - baseline])
    }
}
