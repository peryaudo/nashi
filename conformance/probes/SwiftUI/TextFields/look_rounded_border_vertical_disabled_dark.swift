// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// Border pixels of an empty vertical rounded field disabled, in the dark style.

// Premultiplied sRGB pixels of a view's drawing at three pixels to a point.
private struct Picture {
    var width = 0
    var height = 0
    var bytes: [UInt8] = []

    @MainActor
    init?(_ view: UIView, hierarchy: Bool) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { output in
            if hierarchy {
                _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
            } else {
                view.layer.render(in: output.cgContext)
            }
        }
        guard let drawn = image.cgImage,
              let context = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8,
                                      bytesPerRow: drawn.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else {
            return nil
        }
        context.setBlendMode(.copy)
        context.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
        width = drawn.width
        height = drawn.height
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: drawn.width * drawn.height * 4))
        withExtendedLifetime(context) {}
    }

    // Column and row are counted in pixels from the top left.
    func color(_ column: Int, _ row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [0, 0, 0, 0] }
        let offset = (row * width + column) * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
}

private struct FieldFrame: PreferenceKey {
    static let defaultValue: [Double] = []
    static func reduce(value: inout [Double], nextValue: () -> [Double]) {
        let next = nextValue()
        if !next.isEmpty { value = next }
    }
}

@MainActor
private final class Journal {
    var frame: [Double] = []
}

// Hosts a field 150 points wide at (10, 10) on a plain background and records the border's pixels.
@MainActor
private func report<V: View>(_ r: Recorder, _ content: V, style: UIUserInterfaceStyle, dots: Bool = false) {
    let journal = Journal()
    let root = content
        .textFieldStyle(.roundedBorder)
        .frame(width: 150)
        .background(GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: FieldFrame.self, value: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ])
        })
        .padding(.leading, 10).padding(.top, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(style == .dark ? Color.black : Color.white)
        .ignoresSafeArea()
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(FieldFrame.self) { journal.frame = $0 }
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 170, height: 70))
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.isHidden = false
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    let frame = journal.frame
    guard frame.count == 4, let picture = Picture(host.view, hierarchy: true) else {
        r.record("pixelsAvailable", false)
        return
    }
    r.record("frame", frame, as: .geometry)
    let left = Int((frame[0] * 3).rounded())
    let top = Int((frame[1] * 3).rounded())
    let middle = Int(((frame[0] + frame[2] / 2) * 3).rounded())
    let center = Int(((frame[1] + frame[3] / 2) * 3).rounded())
    // From 2 points outside the edge to 4 points inside it, one sample a pixel.
    r.record("top", (top - 6..<top + 12).map { picture.color(middle, $0) }, as: .sample)
    r.record("left", (left - 6..<left + 12).map { picture.color($0, center) }, as: .sample)
    r.record("inside", [picture.color(middle, center)], as: .sample)
}

@MainActor
func probe_SwiftUI_TextFields_look_rounded_border_vertical_disabled_dark(_ r: Recorder) {
    report(r, TextField("", text: .constant(""), axis: .vertical).disabled(true), style: .dark)
}
