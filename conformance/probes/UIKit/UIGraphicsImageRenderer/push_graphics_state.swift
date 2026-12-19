// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_push_graphics_state(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { Double($0) }
    }

    func state(_ c: CGContext) -> [String: Any] {
        let t = c.ctm
        let u = c.userSpaceToDeviceSpaceTransform
        return ["ctm": [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }, "device": [u.a, u.b, u.c, u.d, u.tx, u.ty].map { Double($0) },
                "clip": rectValues(c.boundingBoxOfClipPath), "empty": c.isPathEmpty, "interpolation": c.interpolationQuality.rawValue,
                "width": c.width, "height": c.height, "bits": [c.bitsPerComponent,c.bitsPerPixel],
                "row": c.bytesPerRow, "alpha": c.alphaInfo.rawValue, "bitmap": c.bitmapInfo.rawValue,
                "space": (c.colorSpace?.name as String?) as Any]
    }

    func sample(_ c: CGContext, x: Int, row: Int) -> [Double] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = row * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }

    let c = CGContext(data: nil, width: 40, height: 30, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    UIGraphicsPushContext(c)
    defer { UIGraphicsPopContext() }
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    r.record("initial", state(c))
    UIGraphicsPushContext(c)
    c.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
    c.translateBy(x: 4, y: 3)
    c.clip(to: CGRect(x: 2, y: 3, width: 14, height: 12))
    UIGraphicsPopContext()
    r.record("popped", state(c))
    c.fill(CGRect(x: -10, y: -10, width: 60, height: 50))
    r.record("fill", sample(c, x: 12, row: 18), as: .sample)
    r.record("outsideChangedClip", sample(c, x: 30, row: 4), as: .sample)
}
