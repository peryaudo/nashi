// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_callbacks_without_writer_finalized(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    var silent = CGDataConsumerCallbacks(putBytes: nil, releaseConsumer: nil)
    let consumer = CGDataConsumer(info: nil, cbks: &silent)!
    // Releasing a consumer without putBytes is not observed here, so both are retained for good.
    _ = Unmanaged.passRetained(consumer)
    let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)
    r.record("destination", destination != nil)
    if let destination {
        _ = Unmanaged.passRetained(destination)
        CGImageDestinationAddImage(destination, picture(), nil)
        r.record("finalized", CGImageDestinationFinalize(destination))
    }
}
