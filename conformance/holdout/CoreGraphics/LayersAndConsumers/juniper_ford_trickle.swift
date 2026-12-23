// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class TrickleLog {
    var bytes: [UInt8] = []
    var calls = 0
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_juniper_ford_trickle(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, _, count in
        let log = Unmanaged<TrickleLog>.fromOpaque(info!).takeUnretainedValue()
        log.calls += 1
        // A bound on the number of calls, in case a short write is asked for again without end.
        if log.calls > 2000 { return count }
        // Only the first call writes anything.
        return log.calls == 1 ? min(count, 3) : 0
    }, releaseConsumer: nil)
    let log = TrickleLog()
    autoreleasepool {
        let consumer = CGDataConsumer(info: Unmanaged.passUnretained(log).toOpaque(), cbks: &callbacks)!
        let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, picture(), nil)
        r.record("finalized", CGImageDestinationFinalize(destination))
    }
    r.record("askedAgain", log.calls > 1)
    r.record("gaveUp", log.calls <= 2000)
    withExtendedLifetime(log) {}
}
