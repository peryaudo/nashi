// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_path_construction_singular_ctm(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let rect = CGRect(x: 16, y: 16, width: 32, height: 32)
    let path = CGPath(rect: rect, transform: nil)
    c.scaleBy(x: 0, y: 1)

    c.addRect(rect)
    r.record("rectangle", c.isPathEmpty)
    c.beginPath()

    c.addEllipse(in: rect)
    r.record("ellipse", c.isPathEmpty)
    c.beginPath()

    c.addPath(path)
    r.record("addedPath", c.isPathEmpty)
    c.beginPath()

    c.move(to: CGPoint(x: 16, y: 16))
    r.record("move", c.isPathEmpty)
    c.addLine(to: CGPoint(x: 48, y: 48))
    r.record("line", c.isPathEmpty)
}
