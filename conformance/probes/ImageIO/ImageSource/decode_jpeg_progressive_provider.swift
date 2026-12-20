// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_decode_jpeg_progressive_provider(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgr/wgARCAAgADADASIAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAcI/8QAGAEBAAMBAAAAAAAAAAAAAAAACAQFBwb/2gAMAwEAAhADEAAAAZqKdVKVNaVGNYRjXHwyOwa6yLroxagBi1D/xAAUEAEAAAAAAAAAAAAAAAAAAABA/9oACAEBAAEFAkf/xAAdEQABAgcAAAAAAAAAAAAAAAAQAAcIREWCg8LD/9oACAEDAQE/AVENTM3ItvNWbj//xAAbEQABBAMAAAAAAAAAAAAAAAAQAAQIQUWDw//aAAgBAgEBPwFOKMjsXu5D/8QAFBABAAAAAAAAAAAAAAAAAAAAQP/aAAgBAQAGPwJH/8QAFBABAAAAAAAAAAAAAAAAAAAAQP/aAAgBAQABPyFH/9oADAMBAAIAAwAAABAAAAAAD//EABQRAQAAAAAAAAAAAAAAAAAAACD/2gAIAQMBAT8QR1//xAAWEQEBAQAAAAAAAAAAAAAAAADBACD/2gAIAQIBAT8QkM3/AP/EABQQAQAAAAAAAAAAAAAAAAAAAED/2gAIAQEAAT8QR//Z")!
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
        if let data = image.dataProvider?.data {
            let bytes = Array(data as Data)
            var samples: [[UInt8]] = []
            for (x, y) in points {
                let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
                let count = max(1, (image.bitsPerPixel + 7) / 8)
                if first >= 0 && first + count <= bytes.count {
                    samples.append(Array(bytes[first..<(first + count)]))
                }
            }
            r.record(label + "_provider", samples)
        }
    }
    observe(CGImageSourceCreateImageAtIndex(source, 0, nil), "image")
}
