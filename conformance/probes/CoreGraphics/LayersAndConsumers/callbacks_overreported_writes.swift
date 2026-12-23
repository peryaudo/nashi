// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class OverLog {
    var limit = 0
    var counts: [Int] = []
    var accepted = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_overreported_writes(_ r: Recorder) {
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
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, _, count in
        let log = Unmanaged<OverLog>.fromOpaque(info!).takeUnretainedValue()
        log.counts.append(count)
        return count + 7
    }, releaseConsumer: nil)
    let image = picture()
    let total = reference(image).count
    let log = OverLog()
    autoreleasepool {
        let consumer = CGDataConsumer(info: Unmanaged.passUnretained(log).toOpaque(), cbks: &callbacks)!
        r.record("finalized", write(image, consumer))
    }
    r.record("askedExactlyAll", log.counts.reduce(0, +) == total)
    r.record("calls", log.counts.count)
    r.record("counts", log.counts.prefix(8).map { count -> String in
        if count == total { return "whole" }
        if count > 0 && count < total { return "whole-\(total - count)" }
        return "\(count)"
    })
    withExtendedLifetime(log) {}
}
