// SPDX-License-Identifier: Apache-2.0
// Pillow quality-100 CMYK JPEG, one constant 8 x 8 block per input.
// First four channel ramps on zero CMYK, then four on the nonzero baseline;
// two equal-CMY ramps at fixed K, then the four original decode fixture colors.
// Levels [0, 16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 255], nonzero baseline (48, 112, 176, 96).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_jpeg_cmyk_drawn_ramps(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/7gAOQWRvYmUAZAAAAAAA/9sAQwABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB/8AAFAgACAVwBEMRAE0RAFkRAEsRAP/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/aAA4EQwBNAFkASwAAPwD+/iv7+K/v4r+/ivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6KKK/3+KKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hooor/f4oooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooorweiiiv9/iiiiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6K/h/r/J/r/T4r5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooor5/ooorweiiiv8AZ4r+4Ciiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivn+iiivB6KKK/0eK/1gKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hooor+niv7AKKKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK+f6KKK8Hr9gK/uAr/WAr/f4r5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/or5/r5/r5/orwevB68Hor/f4r/f4r/f4r+P+vn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivn+vn+vn+ivB68Hrweiv9pCv0Yr+jCv7AK/yr6/0iK+oKK8Hr+N+v9BCiv8AZor+tCv8jeiv/9k=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
          let sourceSpace = image.colorSpace,
          let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("created", false)
        return
    }
    r.record("sourceSpace", sourceSpace.name.map { String(describing: $0) })
    r.record("sourceModel", sourceSpace.model.rawValue)
    let w = image.width
    let h = image.height
    r.record("layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
    r.record("decode", image.decode.map { Array(UnsafeBufferPointer(start: $0, count: sourceSpace.numberOfComponents * 2)).map { Double($0) } })
    let columns = stride(from: 4, to: w, by: 8)
    let y = h / 2
    if let data = image.dataProvider?.data {
        let bytes = Array(data as Data)
        let samples = columns.compactMap { x -> [UInt8]? in
            let offset = y * image.bytesPerRow + x * 4
            guard offset + 4 <= bytes.count else { return nil }
            return Array(bytes[offset..<(offset + 4)])
        }
        r.record("provider", samples)
    }
    guard let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                                  bytesPerRow: w * 4, space: destination,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let memory = context.data else {
        r.record("drawn", nil)
        return
    }
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    let bytes = memory.assumingMemoryBound(to: UInt8.self)
    r.record("drawn", columns.map { x in
        let offset = y * w * 4 + x * 4
        return (0..<4).map { bytes[offset + $0] }
    })
}
