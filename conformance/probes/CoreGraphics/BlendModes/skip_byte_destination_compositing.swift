// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_skip_byte_destination_compositing(_ r: Recorder) {
    let full = CGRect(x: 0, y: 0, width: 24, height: 24)
    let modes: [(String, CGBlendMode)] = [("copy", .copy), ("clear", .clear), ("sourceIn", .sourceIn), ("sourceOut", .sourceOut), ("sourceAtop", .sourceAtop), ("destinationOver", .destinationOver), ("destinationIn", .destinationIn), ("destinationOut", .destinationOut), ("destinationAtop", .destinationAtop), ("xor", .xor), ("plusDarker", .plusDarker), ("plusLighter", .plusLighter)]
    // Label, gray color space, alpha layout, stored bytes of a supplied pixel without its skipped byte.
    let formats: [(String, Bool, CGImageAlphaInfo, [UInt8])] = [
        ("gray last", true, .noneSkipLast, [90]),
        ("rgb last", false, .noneSkipLast, [60, 140, 220]),
        ("rgb first", false, .noneSkipFirst, [60, 140, 220])
    ]
    // "new" is unpainted, "cleared" is painted and cleared, numbers are supplied skipped bytes.
    let states: [String] = ["new", "cleared", "0", "100", "200"]
    for (name, mode) in modes {
        for (format, gray, info, color) in formats {
            let pixelBytes = color.count + 1
            for state in states {
                for operation in ["fill", "layer end"] {
                    for sourceAlpha in [1, 0.6] as [CGFloat] {
                        let stride = 24 * pixelBytes
                        var supplied: UnsafeMutablePointer<UInt8>? = nil
                        if let skipped = UInt8(state) {
                            let pixel = info == .noneSkipFirst ? [skipped] + color : color + [skipped]
                            let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 24 * stride)
                            for index in 0..<(24 * stride) { buffer[index] = pixel[index % pixelBytes] }
                            supplied = buffer
                        }
                        defer { supplied?.deallocate() }
                        let c = CGContext(data: supplied, width: 24, height: 24, bitsPerComponent: 8,
                                          bytesPerRow: stride,
                                          space: gray ? CGColorSpaceCreateDeviceGray() : CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: info.rawValue)!
                        if state == "cleared" {
                            c.setFillColor(red: 0.6, green: 0.3, blue: 0.8, alpha: 1)
                            c.fill(full)
                            c.clear(full)
                        }
                        c.setBlendMode(mode)
                        if operation == "layer end" { c.beginTransparencyLayer(auxiliaryInfo: nil) }
                        if gray {
                            c.setFillColor(gray: 0.35, alpha: sourceAlpha)
                        } else {
                            c.setFillColor(red: 0.9, green: 0.3, blue: 0.6, alpha: sourceAlpha)
                        }
                        c.fill(CGRect(x: 8, y: 0, width: 8, height: 24))
                        if operation == "layer end" { c.endTransparencyLayer() }
                        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                        // Every stored byte outside and inside the source band.
                        let samples = [4, 12].map { x in
                            (0..<pixelBytes).map { Double(bytes[12 * c.bytesPerRow + x * pixelBytes + $0]) / 255 }
                        }
                        r.record("\(name) \(format) \(state) \(operation) source \(Int(sourceAlpha * 100))",
                                 samples, as: .sample)
                        withExtendedLifetime(c) {}
                    }
                }
            }
        }
    }
}
