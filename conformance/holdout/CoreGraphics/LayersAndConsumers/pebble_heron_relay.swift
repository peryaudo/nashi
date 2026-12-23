// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class HeronLog {
    var bytes: [UInt8] = []
    var calls = 0
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_pebble_heron_relay(_ r: Recorder) {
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
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, buffer, count in
        let log = Unmanaged<HeronLog>.fromOpaque(info!).takeUnretainedValue()
        log.calls += 1
        log.bytes += UnsafeRawBufferPointer(start: buffer, count: count)
        return count
    }, releaseConsumer: { info in
        Unmanaged<HeronLog>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    let image = picture()
    let expected = reference(image)
    let log = HeronLog()
    let info = Unmanaged.passUnretained(log).toOpaque()
    var destination: CGImageDestination?
    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &callbacks)!
        destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)
    }
    r.record("callsAtCreation", log.calls > 0)
    r.record("releasedEarly", log.released)
    autoreleasepool {
        CGImageDestinationAddImage(destination!, image, nil)
        r.record("callsAfterAdd", log.calls > 0)
        r.record("finalized", CGImageDestinationFinalize(destination!))
    }
    r.record("releasedAfterFinalize", log.released)
    autoreleasepool {
        destination = nil
    }
    r.record("releasedAfterAll", log.released)
    r.record("wrote", !log.bytes.isEmpty)
    r.record("signature", log.bytes.starts(with: expected.prefix(8)))
    withExtendedLifetime(log) {}
}
