// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_alder_summit_scroll(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func contents(_ data: NSMutableData) -> [UInt8] {
        data.length == 0 ? [] : [UInt8](UnsafeRawBufferPointer(start: data.bytes, count: data.length))
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    func reference(_ image: CGImage) -> [UInt8] {
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        _ = CGImageDestinationFinalize(destination)
        return contents(data)
    }
    let file = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-consumer-alder")
    try? FileManager.default.removeItem(at: file)
    defer { try? FileManager.default.removeItem(at: file) }
    _ = FileManager.default.createFile(atPath: file.path, contents: Data(repeating: 65, count: 4000))
    let image = picture()
    let expected = reference(image)
    func state() -> Int? { (try? Data(contentsOf: file))?.count }
    autoreleasepool {
        let consumer = CGDataConsumer(url: file as CFURL)!
        let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
        r.record("sizeAtCreation", state())
        CGImageDestinationAddImage(destination, image, nil)
        r.record("sizeAfterAdd", state())
        r.record("finalized", CGImageDestinationFinalize(destination))
    }
    r.record("onlyImage", (try? Data(contentsOf: file)).map { [UInt8]($0) } == expected)
}
