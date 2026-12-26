// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

// Pixels across the top and left edges of a disabled rounded field in the light style.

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

// A field of 150 by 40 points at (10, 10) on a plain background of 170 by 60 points.
@MainActor
private func draw(style: UIUserInterfaceStyle, enabled: Bool, background: UIColor) -> Picture? {
    let field = UITextField(frame: CGRect(x: 10, y: 10, width: 150, height: 40))
    field.borderStyle = .roundedRect
    field.isEnabled = enabled
    let panel = UIView(frame: CGRect(x: 0, y: 0, width: 170, height: 60))
    panel.backgroundColor = background
    panel.addSubview(field)
    let controller = UIViewController()
    controller.view.addSubview(panel)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 170, height: 60))
    window.overrideUserInterfaceStyle = style
    window.rootViewController = controller
    window.isHidden = false
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    return Picture(panel, hierarchy: true)
}

@MainActor
func probe_UIKit_TextInput_look_border_edges_light_disabled(_ r: Recorder) {
    let grounds: [(String, UIColor)] = [("white", .white), ("blue", UIColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1))]
    for (key, ground) in grounds {
        guard let picture = draw(style: .light, enabled: false, background: ground) else {
            r.record(key + ".pixelsAvailable", false)
            continue
        }
        // From 2 points outside the edge to 4 points inside it, one sample a pixel.
        r.record(key + ".top", (24..<42).map { picture.color(255, $0) }, as: .sample)
        r.record(key + ".left", (24..<42).map { picture.color($0, 90) }, as: .sample)
        r.record(key + ".inside", [picture.color(255, 90)], as: .sample)
    }
}
