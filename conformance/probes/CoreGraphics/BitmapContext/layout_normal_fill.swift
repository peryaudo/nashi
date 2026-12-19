// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_layout_normal_fill(_ r: Recorder) {
    let rgb = CGColorSpaceCreateDeviceRGB()
    let gray = CGColorSpaceCreateDeviceGray()
    let rgbPixels: [[UInt8]] = [[24, 60, 105, 153], [75, 139, 201, 255]]
    var layouts: [(String, CGColorSpace, UInt32, [[UInt8]])] = []
    for order: UInt32 in [0, 8192, 16384] {
        for alpha: UInt32 in [1, 2, 5, 6] {
            let pixels = rgbPixels.map { pixel -> [UInt8] in
                let ordered = (alpha == 2 || alpha == 6)
                    ? [pixel[3], pixel[0], pixel[1], pixel[2]] : pixel
                return order == 8192 ? Array(ordered.reversed()) : ordered
            }
            layouts.append(("rgb", rgb, order | alpha, pixels))
        }
    }
    layouts += [
        ("gray", gray, 0, [[73], [171]]),
        ("gray", gray, 1, [[73, 153], [171, 255]]),
        ("gray", gray, 5, [[73, 153], [171, 255]]),
        ("gray", gray, 7, [[153], [255]])
    ]
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 32)
    defer { memory.deallocate() }
    let bytes = memory.initializeMemory(as: UInt8.self, repeating: 0, count: 256)
    for (name, space, info, pixels) in layouts {
        for (index, pixel) in pixels.enumerated() {
            let pixelSize = pixel.count
            let stride = 8 * pixelSize
            for offset in 0..<(8 * stride) {
                bytes[offset] = pixel[offset % pixelSize]
            }
            let key = "\(name).\(info).\(index)"
            let c = CGContext(data: memory, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: stride, space: space, bitmapInfo: info)
            r.record(key + ".created", c != nil)
            guard let c else { continue }
            c.setBlendMode(.normal)
            c.setFillColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.4)
            c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
            r.record(key + ".pixel", (0..<pixelSize).map { Int(bytes[4 * stride + 4 * pixelSize + $0]) })
            withExtendedLifetime(c) {}
        }
    }
}
