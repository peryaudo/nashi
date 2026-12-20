// SPDX-License-Identifier: Apache-2.0
// Pillow quality-100 CMYK JPEG, one constant 8 x 8 block per input.
// First four channel ramps on zero CMYK, then four on the nonzero baseline;
// two equal-CMY ramps at fixed K, then the four original decode fixture colors.
// Levels [0, 23, 47, 71, 95, 119, 143, 167, 191, 215, 239, 255], nonzero baseline (73, 137, 201, 131).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_fern_copper_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/7gAOQWRvYmUAZAAAAAAA/9sAQwABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB/8AAFAgACAPgBEMRAE0RAFkRAEsRAP/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/aAA4EQwBNAFkASwAAPwD+/iv7+K/v4r+/ivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv9/iiiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv8Af4oooor5Hooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor5/ooor/f4oooor5Hooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor4/ooor5/or/O3r/G3r++Cvkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv9bCv9Eiiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+iiiv7sK/2SKKKK+R6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+P6KKK+f6KKK/bCv9Biiiivkeiiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivj+iiivn+v6SK/0SK/2SK/3+K+R6+R6+R6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+f6+f6+f6K/3+K/3+K/3+K/z56+R6+R6+R6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+P6+P6+P6K+f6+f6+f6K/2kK/Riv6MK/wBBiv8AKvr/AEiK+oKK8Hr+N+v9BCiv9miv60K/yN6K/9k=")!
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
