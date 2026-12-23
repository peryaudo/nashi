// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_surveyor_notebook_coordinates(_ r: Recorder) {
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
    context.textMatrix = CGAffineTransform(a: 3, b: 0, c: 0, d: 5, tx: 2, ty: 9)
    context.textPosition = CGPoint(x: 6.5, y: 8.25)
    context.saveGState()
    context.textMatrix = .identity
    context.scaleBy(x: 3, y: 3)
    context.restoreGState()
    position("position", context)
    matrix("matrix", context)
}
