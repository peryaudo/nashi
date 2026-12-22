// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_layer_end_saturation(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("saturation", .saturation)]
    let formats: [(String, CGImageAlphaInfo, Int, CGFloat)] = [("none", .none, 1, 1), ("premultipliedLast", .premultipliedLast, 2, 0.5), ("noneSkipLast", .noneSkipLast, 2, 1)]
    for (name, mode) in modes {
        for (format, info, pixelBytes, destinationAlpha) in formats {
            for (label, sourceAlpha) in [("opaque", CGFloat(1)), ("translucent", CGFloat(0.6))] {
                let key = name + " " + format + " " + label
                guard let c = CGContext(data: nil, width: 24, height: 24, bitsPerComponent: 8, bytesPerRow: 0,
                                        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: info.rawValue) else {
                    r.record(key, "no context")
                    continue
                }
                c.setFillColor(gray: 0.8, alpha: destinationAlpha)
                c.fill(full)
                c.setBlendMode(mode)
                c.beginTransparencyLayer(auxiliaryInfo: nil)
                c.setFillColor(gray: 0.35, alpha: sourceAlpha)
                c.fill(CGRect(x: 8, y: 0, width: 8, height: 24))
                c.endTransparencyLayer()
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                // Stored bytes outside and inside the source band.
                let samples = [4, 12].map { x in
                    let offset = 12 * c.bytesPerRow + x * pixelBytes
                    return (0..<pixelBytes).map { Double(bytes[offset + $0]) / 255 }
                }
                r.record(key, samples, as: .sample)
            }
        }
    }
}
