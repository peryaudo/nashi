// SPDX-License-Identifier: Apache-2.0
// Same Linux fixture as frame_composition_gif_background; independent sources, all frames requested in two orders.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_frame_order_gif_background(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODlhMAAgAIEAAOaqIyi0WhlQ3NIjRiH/C05FVFNDQVBFMi4wAwEBAAAh+QQACgAAACwAAAAAMAAgAAAIsAAHCBxIsKDBgQESKlzIsKHCgxAjOpxIMaLFghQzMrzIcYDGjwE6XgSpUaRFkhlNSkQ5USVEli1dGoTpUOZMmhttEsSZU6dAngt9IgSaUOhPoiGNIk0qdKmAp1CjSp0KFYDVq1izar1KtavXrWDDeh0rNazZrGTTCjjLFoBasm3Pvh0b1+zcr3XB3u2aV+/eqX23/gUcGO3gqIUNH36aGOviqo2tPmYc2e3kypYfYw4IACH5BAkLAAUALBAACAAQABAAguaqI1DceCi0WtIjRhlQ3AAAAAAAAAAAAAgdAAMIHEiwoMGDCBMqXMiwocOHECNKnEixosWBAQEAIfkEAQwABgAsIAAQABAAEACCUNx4KLRa5qojGVDc0iNGaSi+AAAAAAAACB0ACwgcSLCgwYMIEypcyLChw4cQI0qcSLGixYEBAQA7")!
    guard let sequential = CGImageSourceCreateWithData(data as CFData, nil),
          let lastFirst = CGImageSourceCreateWithData(data as CFData, nil) else {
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
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4), (w/2, 3*h/8), (w/2, 5*h/8), (5*w/6, 5*h/8), (w/12, h/8)]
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
    for index in [0, 1, 2] {
        observe(CGImageSourceCreateImageAtIndex(sequential, index, nil), "sequential_\(index)")
    }
    for index in [2, 1, 0] {
        observe(CGImageSourceCreateImageAtIndex(lastFirst, index, nil), "last_first_\(index)")
    }
}
