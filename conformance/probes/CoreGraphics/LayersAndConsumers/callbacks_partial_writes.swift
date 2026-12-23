// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class PartialLog {
    var limit = 0
    var counts: [Int] = []
    var accepted = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_partial_writes(_ r: Recorder) {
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
        let log = Unmanaged<PartialLog>.fromOpaque(info!).takeUnretainedValue()
        log.counts.append(count)
        // A bound on the number of calls, in case a refused write is asked for again without end.
        if log.counts.count > 2000 { return count }
        let taken = min(count, log.limit)
        log.accepted += taken
        return taken
    }, releaseConsumer: nil)
    let image = picture()
    let total = reference(image).count
    for (name, limit) in [("zero", 0), ("five", 5)] {
        let log = PartialLog()
        log.limit = limit
        autoreleasepool {
            let consumer = CGDataConsumer(info: Unmanaged.passUnretained(log).toOpaque(), cbks: &callbacks)!
            r.record(name + "Finalized", write(image, consumer))
        }
        r.record(name + "CalledAgain", log.counts.count > 1)
        r.record(name + "GaveUp", log.counts.count <= 2000)
        r.record(name + "SecondIsRemainder", log.counts.count > 1 && log.counts[1] == log.counts[0] - min(log.counts[0], limit))
        r.record(name + "TookAll", log.accepted == total)
        withExtendedLifetime(log) {}
    }
}
