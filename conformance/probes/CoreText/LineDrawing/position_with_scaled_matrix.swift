// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_position_with_scaled_matrix(_ r: Recorder) {
    // A 256 by 256 white bitmap; sample points are in its own coordinates, y upward from the bottom.
    func canvas() -> CGContext? {
        guard let context = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            r.record("context", false)
            return nil
        }
        context.saveGState()
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
        context.restoreGState()
        return context
    }
    func matrix(_ key: String, _ context: CGContext) {
        let m = context.textMatrix
        r.record(key, [Double(m.a), Double(m.b), Double(m.c), Double(m.d), Double(m.tx), Double(m.ty)], as: .geometry)
    }
    func position(_ key: String, _ context: CGContext) {
        r.record(key, context.textPosition, as: .geometry)
    }
    guard let context = canvas() else { return }
    context.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 3, tx: 0, ty: 0)
    context.textPosition = CGPoint(x: 10, y: 10)
    position("scaled.position", context)
    matrix("scaled.matrix", context)
    context.textMatrix = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
    context.textPosition = CGPoint(x: 10, y: 20)
    position("turned.position", context)
    matrix("turned.matrix", context)
    context.textMatrix = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 5, ty: 7)
    position("translation.position", context)
    matrix("translation.matrix", context)
}
