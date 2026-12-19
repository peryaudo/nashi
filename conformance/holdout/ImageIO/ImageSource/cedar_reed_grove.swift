// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 38.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_reed_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNgAmAIEAAOaqIyi0WhlQ3NIjRiwAAAAANgAmAEAIzQAHCBxIsKBBgwESKlzIsGHDgxAjDnRIsaJCiRgRWtzIUIDHjyBDihQJoKTJkyhTphzJsuVHlTBjmsxIUyDHmwlr0sR506VPkjKDovxJ1KPQoyWLEkV6VGdGnhydYoS6UapEqhatRsRaUStErhSV/mQqVKxPskHNukQrU21LtjG9HgTrUK5GugvtFsTLUC9Bvnn92gScU/AAwoUFIw5g+DDixovdsoQLU/JIyiotA8V8UnNIzkM9vwRtUvRo0gBMG0WdWjXr1qZfqxbwOiAAOw==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func observe(_ image: CGImage?, _ label: String) {
        guard let image else { r.record(label, nil); return }
        let w = image.width
        let h = image.height
        r.record(label + "_layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4)]
        if let bytes = image.dataProvider?.data {
            let length = CFDataGetLength(bytes)
            if let base = CFDataGetBytePtr(bytes) {
                var samples: [[UInt8]] = []
                for (x, y) in points {
                    let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
                    let count = max(1, (image.bitsPerPixel + 7) / 8)
                    if first >= 0 && first + count <= length {
                        samples.append(Array(UnsafeBufferPointer(start: base + first, count: count)))
                    }
                }
                r.record(label + "_provider", samples)
            }
        }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else { return }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label + "_drawn", points.map { x, y in
            (0..<4).map { Double(bytes[y*w*4+x*4+$0])/255 }
        }, as: .sample)
    }
    observe(CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 28] as CFDictionary), "thumbnail")
}
