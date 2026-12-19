// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_push_distinct_contexts(_ r: Recorder) {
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

    func bitmap() -> CGContext {
        CGContext(data: nil, width: 40, height: 30, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }

    let lower = bitmap()
    let upper = bitmap()
    UIGraphicsPushContext(lower)
    defer { UIGraphicsPopContext() }

    lower.translateBy(x: 2, y: 1)
    lower.clip(to: CGRect(x: 2, y: 2, width: 32, height: 24))
    lower.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    upper.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
    r.record("lowerBefore", state(lower))
    r.record("upperBefore", state(upper))

    UIGraphicsPushContext(upper)
    lower.translateBy(x: 4, y: 3)
    lower.clip(to: CGRect(x: 4, y: 4, width: 16, height: 12))
    lower.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
    upper.translateBy(x: 3, y: 2)
    upper.clip(to: CGRect(x: 3, y: 3, width: 20, height: 16))
    upper.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
    r.record("lowerWhileCovered", state(lower))
    r.record("upperWhileCurrent", state(upper))
    UIGraphicsPopContext()

    r.record("restored", UIGraphicsGetCurrentContext() === lower)
    r.record("lowerAfter", state(lower))
    r.record("upperAfter", state(upper))
    lower.fill(CGRect(x: -10, y: -10, width: 60, height: 50))
    upper.fill(CGRect(x: -10, y: -10, width: 60, height: 50))
    r.record("lowerColor", sample(lower, x: 14, row: 16), as: .sample)
    r.record("upperColor", sample(upper, x: 14, row: 16), as: .sample)
    r.record("lowerOuter", sample(lower, x: 30, row: 10), as: .sample)
    r.record("upperOuter", sample(upper, x: 30, row: 10), as: .sample)
}
