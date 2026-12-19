// SPDX-License-Identifier: Apache-2.0
// Linux zlib stored deflate; cut after all even Adam7 rows, before odd rows.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_partial_retained_interlaced(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAIAAAGssVzdAAAJOElEQVR4AQAsCdP2ANIjRtIjRtIjRii0Wii0Wii0WgDSI0bSI0bSI0YotFootFootFoAGVDcGVDcGVDc5qoj5qoj5qojABlQ3BlQ3BlQ3OaqI+aqI+aqIwDSI0bSI0bSI0YotFootFootFoA0iNG0iNG0iNGKLRaKLRaKLRaABlQ3BlQ3BlQ3OaqI+aqI+aqIwAZUNwZUNwZUNzmqiPmqiPmqiMA0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0WgAZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qojANIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0WgAZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiMA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAAAD//7nJpq4AAAkZSURBVAEQCe/2ANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFoA0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNG0iNGKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaKLRaANIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRtIjRii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0Wii0WgDSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0bSI0YotFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFootFoAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqIwAZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNwZUNzmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiPmqiMAGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDcGVDc5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qoj5qojABlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3BlQ3OaqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI+aqI8NIHfmARAelAAAAAElFTkSuQmCC")!
    func observe(_ image: CGImage?, _ label: String) {
        guard let image else { r.record(label, nil); return }
        let w = image.width
        let h = image.height
        r.record(label + "_layout", [w, h, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4), (w/4, h/8), (w/4, h/8+1), (w/4, 7*h/8), (w/4, 7*h/8+1)]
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
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, Data(data.prefix(2405)) as CFData, false)
    let partial = CGImageSourceCreateImageAtIndex(source, 0, nil)
    observe(partial, "partial")
    CGImageSourceUpdateData(source, data as CFData, true)
    observe(partial, "retained")
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "complete")
}
