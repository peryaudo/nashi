// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_rotated_curves(_ r: Recorder) {
    let rect = CGRect(x: -24, y: -14, width: 48, height: 28)
    for rounded in [false, true] {
        let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let key = rounded ? "rounded" : "ellipse"
        func recordBounds(_ stage: String) {
            let bounds = c.boundingBoxOfClipPath
            r.record("\(key)_\(stage)_null", bounds.isNull)
            r.record("\(key)_\(stage)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
        }
        c.translateBy(x: 64.25, y: 63.75)
        c.rotate(by: .pi / 5)

        // Compare the clip with both documented path bounds in device space.
        let reference = CGMutablePath()
        if rounded {
            c.addPath(CGPath(roundedRect: rect, cornerWidth: 12, cornerHeight: 8, transform: nil))
            reference.addRoundedRect(in: rect, cornerWidth: 12, cornerHeight: 8, transform: c.ctm)
        } else {
            c.addEllipse(in: rect)
            reference.addEllipse(in: rect, transform: c.ctm)
        }
        let controlBounds = reference.boundingBox
        let curveBounds = reference.boundingBoxOfPath
        r.record("\(key)_control", [Double(controlBounds.origin.x), Double(controlBounds.origin.y), Double(controlBounds.size.width), Double(controlBounds.size.height)])
        r.record("\(key)_curve", [Double(curveBounds.origin.x), Double(curveBounds.origin.y), Double(curveBounds.size.width), Double(curveBounds.size.height)])

        c.clip()
        recordBounds("rotated")
        c.rotate(by: -.pi / 5)
        c.translateBy(x: -64.25, y: -63.75)
        recordBounds("device")
    }
}
