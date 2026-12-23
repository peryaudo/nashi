// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_saddle_marsh_ledger(_ r: Recorder) {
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
    let image = picture()
    let expected = reference(image)
    let data = NSMutableData()
    data.append([UInt8](repeating: 9, count: 1000), length: 1000)
    let consumer = CGDataConsumer(data: data as CFMutableData)!
    let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
    r.record("atCreation", data.length)
    CGImageDestinationAddImage(destination, image, nil)
    r.record("grewAtAdd", data.length > 1000)
    r.record("finalized", CGImageDestinationFinalize(destination))
    r.record("prefixKept", contents(data).starts(with: [UInt8](repeating: 9, count: 1000)))
    r.record("lengthIsSum", data.length == 1000 + expected.count)
}
