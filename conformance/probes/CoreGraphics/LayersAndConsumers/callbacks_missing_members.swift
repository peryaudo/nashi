// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class ReleaseCount {
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_missing_members(_ r: Recorder) {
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
    let releases = ReleaseCount()
    let info = Unmanaged.passUnretained(releases).toOpaque()
    var silent = CGDataConsumerCallbacks(putBytes: nil, releaseConsumer: { info in
        Unmanaged<ReleaseCount>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &silent)
        r.record("nilPutBytesCreated", consumer != nil)
        r.record("releasedWhileHeld", releases.released)
    }
    r.record("releasedAfter", releases.released)
    var writer = CGDataConsumerCallbacks(putBytes: { _, _, count in count }, releaseConsumer: nil)
    autoreleasepool {
        let consumer = CGDataConsumer(info: nil, cbks: &writer)
        r.record("nilInfoCreated", consumer != nil)
        if let consumer {
            r.record("finalized", write(picture(), consumer))
        }
    }
    withExtendedLifetime(releases) {}
}
