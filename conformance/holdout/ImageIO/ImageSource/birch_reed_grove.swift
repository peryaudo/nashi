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

func probe_ImageIO_ImageSource_birch_reed_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAmADYDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+ufgH/yJ+pf9hOT/wBFRV8ln38Zen6s/wCRv9vh/wAnhy3/ALFlH/1Kxh7fXiH+IYUAFAH5r1+kH/pQBQAUAfXPwD/5E/Uv+wnJ/wCioq+Sz7+MvT9Wf8jf7fD/AJPDlv8A2LKP/qVjD2+vEP8AEMKACgD8oP8AhJb7/nlaf98t/jX/AEH/APFM7gT/AKC8X/4Mo/8AzOf9Gn/FZ/xR/wCgDL//AAViP/moP+Elvv8Anlaf98t/jR/xTO4E/wCgvF/+DKP/AMzh/wAVn/FH/oAy/wD8FYj/AOag/wCElvv+eVp/3y3+NH/FM7gT/oLxf/gyj/8AM4f8Vn/FH/oAy/8A8FYj/wCaj9aP2DvhfoHxP+EPiPX9fvNYtLyHxJcWarZyIiFFtbVwSHRjnMjd/Tiv8A/2qlV+C/iFg+F+F/32HrYKniG8R781OdfEU2k6fso8vLSi0nFu7l7zTSXiZlwDg/pQVFx9x9KWGxmGX1OMcG1TpOlT/fRlKNaOIm6jniJptTUeVRSimm5fbH/DNHgT/oLeLf8Av/D/APGq/wAz/wDib/iX/nxQ/wDAan/y087/AIpR+Hf/AEG43/wZQ/8AmYP+GaPAn/QW8W/9/wCH/wCNUf8AE3/Ev/Pih/4DU/8Alof8Uo/Dv/oNxv8A4Mof/Mwf8M0eBP8AoLeLf+/8P/xqj/ib/iX/AJ8UP/Aan/y0P+KUfh3/ANBuN/8ABlD/AOZj+Z6v/Q9P8twoAKAP3R/4Jj/8kF8W/wDY33X/AKRWdf8AHd/pB3/J58s/7FdH/wBS8af7Ifs8/wDki8V/2FT/APTVA/Rev8KD+8AoAKAP5F6/9Og/5fwoAKAP3R/4Jj/8kF8W/wDY33X/AKRWdf8AHd/pB3/J58s/7FdH/wBS8af7Ifs8/wDki8V/2FT/APTVA/Rev8KD+8AoAKAP/9k=")!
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
