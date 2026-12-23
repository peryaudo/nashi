// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

private final class LargeLog {
    var counts: [Int] = []
    var bytes: [UInt8] = []
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_large_image(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func contents(_ data: NSMutableData) -> [UInt8] {
        data.length == 0 ? [] : [UInt8](UnsafeRawBufferPointer(start: data.bytes, count: data.length))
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
    var callbacks = CGDataConsumerCallbacks(putBytes: { info, buffer, count in
        let log = Unmanaged<LargeLog>.fromOpaque(info!).takeUnretainedValue()
        log.counts.append(count)
        log.bytes += UnsafeRawBufferPointer(start: buffer, count: count)
        return count
    }, releaseConsumer: { info in
        Unmanaged<LargeLog>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    let log = LargeLog()
    let info = Unmanaged.passUnretained(log).toOpaque()

    let source = bitmap(256, 256)
    let memory = source.data!.assumingMemoryBound(to: UInt8.self)
    var value: UInt32 = 1
    for index in 0..<(source.bytesPerRow * 256) {
        value = value &* 1664525 &+ 1013904223
        memory[index] = index % 4 == 3 ? 255 : UInt8(truncatingIfNeeded: value >> 24)
    }
    let image = source.makeImage()!
    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &callbacks)!
        r.record("finalized", write(image, consumer))
    }
    r.record("severalCalls", log.counts.count > 1)
    // The length of the file is the encoder's own, so only the equality is recorded.
    r.record("largestCallIsWholeFile", log.counts.max() == reference(image).count)
    withExtendedLifetime((source, log)) {}
}
