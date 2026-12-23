// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_data_shared(_ r: Recorder) {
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
    func write(_ image: CGImage, _ consumer: CGDataConsumer) -> Bool {
        let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination)
    }
    let image = picture()
    let expected = reference(image)
    func report(_ name: String, _ data: NSMutableData) {
        let written = contents(data)
        r.record(name + "Once", written == expected)
        r.record(name + "Twice", written == expected + expected)
        r.record(name + "Empty", written.isEmpty)
    }
    let one = NSMutableData()
    let consumer = CGDataConsumer(data: one as CFMutableData)!
    r.record("first", write(image, consumer))
    r.record("second", write(image, consumer))
    report("oneConsumer", one)
    let two = NSMutableData()
    r.record("third", write(image, CGDataConsumer(data: two as CFMutableData)!))
    r.record("fourth", write(image, CGDataConsumer(data: two as CFMutableData)!))
    report("twoConsumers", two)
}
