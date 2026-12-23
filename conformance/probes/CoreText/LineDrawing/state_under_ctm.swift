// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_state_under_ctm(_ r: Recorder) {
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
    context.textMatrix = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 12, ty: 34)
    context.translateBy(x: 20, y: 30)
    matrix("translated.matrix", context)
    position("translated.position", context)
    context.scaleBy(x: 2, y: 4)
    matrix("scaled.matrix", context)
    position("scaled.position", context)
}
