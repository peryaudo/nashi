// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// Premultiplied pixels of a colored shadow at eight distances along one row, at three pixels to a point.
@MainActor
private func capture<V: View>(_ r: Recorder, _ content: V) {
    let root = content
        .frame(width: 200, height: 100)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    window.overrideUserInterfaceStyle = .light
    window.backgroundColor = .clear
    window.rootViewController = host
    host.view.backgroundColor = .clear
    window.isHidden = false
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let bounds = host.view.bounds
    let image = UIGraphicsImageRenderer(size: bounds.size, format: format).image { _ in
        _ = host.view.drawHierarchy(in: bounds, afterScreenUpdates: true)
    }
    guard let drawn = image.cgImage,
          let context = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("pixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = [0, 4, 8, 12, 16, 20, 26, 34].map { distance -> [Double] in
        let x = (60 + distance) * 3 + 1
        let y = 50 * 3 + 1
        guard x < drawn.width, y < drawn.height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("samples", values, as: .sample)
    withExtendedLifetime(context) {}
}

private func line(_ x: CGFloat) -> Path {
    Path { path in
        path.move(to: CGPoint(x: x, y: 0))
        path.addLine(to: CGPoint(x: x, y: 100))
    }
}

@MainActor
func probe_SwiftUI_Canvas_glow_over_gradient(_ r: Recorder) {
    capture(r, Canvas { context, size in
        let colors = Gradient(colors: [Color(.sRGB, red: 0.05, green: 0.08, blue: 0.2, opacity: 1),
                                       Color(.sRGB, red: 0.02, green: 0.03, blue: 0.08, opacity: 1)])
        context.fill(Path(CGRect(origin: .zero, size: size)),
                     with: .linearGradient(colors, startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
        context.addFilter(.shadow(color: Color.cyan, radius: 12))
        context.drawLayer { layer in
            layer.stroke(line(60), with: .color(Color.cyan), lineWidth: 4)
        }
    })
}
