// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class TimingLog {
    var counts: [Int] = []
    var bytes: [UInt8] = []
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_release_timing(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, buffer, count in
        let log = Unmanaged<TimingLog>.fromOpaque(info!).takeUnretainedValue()
        log.counts.append(count)
        log.bytes += UnsafeRawBufferPointer(start: buffer, count: count)
        return count
    }, releaseConsumer: { info in
        Unmanaged<TimingLog>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    let log = TimingLog()
    let info = Unmanaged.passUnretained(log).toOpaque()

    let image = picture()
    autoreleasepool {
        _ = CGDataConsumer(info: info, cbks: &callbacks)
    }
    r.record("unused", log.released)
    var destination: CGImageDestination?
    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &callbacks)!
        destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)
    }
    r.record("heldByDestination", log.released)
    autoreleasepool {
        CGImageDestinationAddImage(destination!, image, nil)
        r.record("finalized", CGImageDestinationFinalize(destination!))
    }
    r.record("afterFinalize", log.released)
    autoreleasepool {
        destination = nil
    }
    r.record("afterDestination", log.released)
    withExtendedLifetime(log) {}
}
