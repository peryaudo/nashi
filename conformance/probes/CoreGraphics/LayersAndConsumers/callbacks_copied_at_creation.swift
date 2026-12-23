// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class CopyLog {
    var counts: [Int] = []
    var bytes: [UInt8] = []
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_copied_at_creation(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    func write(_ image: CGImage, _ consumer: CGDataConsumer) -> Bool {
        let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination)
    }
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, buffer, count in
        let log = Unmanaged<CopyLog>.fromOpaque(info!).takeUnretainedValue()
        log.counts.append(count)
        log.bytes += UnsafeRawBufferPointer(start: buffer, count: count)
        return count
    }, releaseConsumer: { info in
        Unmanaged<CopyLog>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    let log = CopyLog()
    let info = Unmanaged.passUnretained(log).toOpaque()

    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &callbacks)!
        callbacks.putBytes = { _, _, count in count }
        callbacks.releaseConsumer = nil
        r.record("finalized", write(picture(), consumer))
    }
    r.record("originalWrote", !log.bytes.isEmpty)
    r.record("originalReleased", log.released)
    withExtendedLifetime(log) {}
}
