// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, 16-bit gray samples 12345 and 32768 or four flat RGB palette quadrants with transparent index 0.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_decode_png_palette_transparency(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAMAAABjCgsuAAACplBMVEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAzAABmAACZAADMAAD/AAAAMwAzMwBmMwCZMwDMMwD/MwAAZgAzZgBmZgCZZgDMZgD/ZgAAmQAzmQBmmQCZmQDMmQD/mQAAzAAzzABmzACZzADMzAD/zAAA/wAz/wBm/wCZ/wDM/wD//wAAADMzADNmADOZADPMADP/ADMAMzMzMzNmMzOZMzPMMzP/MzMAZjMzZjNmZjOZZjPMZjP/ZjMAmTMzmTNmmTOZmTPMmTP/mTMAzDMzzDNmzDOZzDPMzDP/zDMA/zMz/zNm/zOZ/zPM/zP//zMAAGYzAGZmAGaZAGbMAGb/AGYAM2YzM2ZmM2aZM2bMM2b/M2YAZmYzZmZmZmaZZmbMZmb/ZmYAmWYzmWZmmWaZmWbMmWb/mWYAzGYzzGZmzGaZzGbMzGb/zGYA/2Yz/2Zm/2aZ/2bM/2b//2YAAJkzAJlmAJmZAJnMAJn/AJkAM5kzM5lmM5mZM5nMM5n/M5kAZpkzZplmZpmZZpnMZpn/ZpkAmZkzmZlmmZmZmZnMmZn/mZkAzJkzzJlmzJmZzJnMzJn/zJkA/5kz/5lm/5mZ/5nM/5n//5kAAMwzAMxmAMyZAMzMAMz/AMwAM8wzM8xmM8yZM8zMM8z/M8wAZswzZsxmZsyZZszMZsz/ZswAmcwzmcxmmcyZmczMmcz/mcwAzMwzzMxmzMyZzMzMzMz/zMwA/8wz/8xm/8yZ/8zM/8z//8wAAP8zAP9mAP+ZAP/MAP//AP8AM/8zM/9mM/+ZM//MM///M/8AZv8zZv9mZv+ZZv/MZv//Zv8Amf8zmf9mmf+Zmf/Mmf//mf8AzP8zzP9mzP+ZzP/MzP//zP8A//8z//9m//+Z///M//////91g91EAAAAAXRSTlMAQObYZgAAAkNJREFUeJxtUrGSqzAM9KdAc/SkcbpjxjxmSE8ap4Mm/BRpwo/cNfBTtyvJJpmXsWMZIq12VzjvB+9j7aOv4+t9mj8vNzCrjrprrxsv5+b+aU1OQK3C0qXTZ/xmdt5ffX3TXXvdV5RO3djN3/P7Oc+TE8QBwPEt1p8bkFJ8o66SzhGUvrFGoB5xJCVkniMzTtGfB9sAaWZidobdqYAJHaD2P5OwpQMYyNkQW+8zXUrcj3Hc6gjEUZBnbkbtmV0CL6SBzg3lUDL9I4fR+KsC/lwaA2nwN9jESXxMOpqkoxtdmnN9mHqiCZKu9CG1yzpASXnQpZOPpzRxdZ24WDZlvnI2hpcO+oLIImKc75PKGDvpoC6Slmo404MBHx80TmDSTdKhUSEoiOByTbyuXvrgzCxGfkNkd+fnNbnHti7r9nhy/T4fuP3icV+qUPQh4GyLNrR9GcpwYXTMYZYtqcfaw6UtL0Xbc5U9s6vA6B6bYq8/K+K+IHItlyIwrWi/2gLQOFsp0w5AJOoi+cJwL9oqaErZs4QdUBacIAsnqUldFkVN6WWOTpDXxCt32UmfjJRXn6OTfwVbPZIn3AU/5790eKoC4yOOyZMQFkzlleQ4zViNDxWhEzyrDg2UK10YxaVnmoT5RV8V3ayp8tPFGabMa9dpcyaLotsktAKx7J16ggocqgW35bmGzMbUis+HSzaNNIV9MYdSF1PQZpesalNOyaUqdzGPvtSlddmMWEr/SZSSBB0IaKWv1b7tLXFadVKHU7yT3x9QglQ0Kr2ANwAAAABJRU5ErkJggg==")!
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
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "image")
}
