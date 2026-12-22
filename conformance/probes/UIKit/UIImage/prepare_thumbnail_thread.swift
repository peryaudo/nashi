// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

private struct Outcome: Sendable {
    var onMainThread = false
    var afterReturn = false
    var size: [Double]?
    var scale: Double?
    var orientation: Int?
}

private final class Mailbox: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Outcome?
    var outcome: Outcome? {
        get { lock.lock(); defer { lock.unlock() }; return stored }
        set { lock.lock(); defer { lock.unlock() }; stored = newValue }
    }
}

@MainActor
func probe_UIKit_UIImage_prepare_thumbnail_thread(_ r: Recorder) {
    func bitmap() -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255], [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<24 {
            for x in 0..<40 { bytes += colors[(y < 12 ? 0 : 2) + (x < 20 ? 0 : 1)] }
        }
        return CGImage(width: 40, height: 24, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 160,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let source = UIImage(cgImage: bitmap(), scale: 2, orientation: .up)
    let mailbox = Mailbox()
    let returned = DispatchSemaphore(value: 0)
    source.prepareThumbnail(of: CGSize(width: 16, height: 12)) { image in
        var outcome = Outcome()
        outcome.onMainThread = Thread.isMainThread
        // A handler run inside the call cannot see the signal sent after it.
        outcome.afterReturn = returned.wait(timeout: .now() + 0.2) == .success
        outcome.size = image.map { [Double($0.size.width), Double($0.size.height)] }
        outcome.scale = image.map { Double($0.scale) }
        outcome.orientation = image?.imageOrientation.rawValue
        mailbox.outcome = outcome
    }
    returned.signal()
    r.record("called", ProbeRunLoop.run(until: { mailbox.outcome != nil }, timeout: 0.6))
    if let outcome = mailbox.outcome {
        r.record("onMainThread", outcome.onMainThread)
        r.record("afterReturn", outcome.afterReturn)
    }
    guard let outcome = mailbox.outcome else { return }
    r.record("nil", outcome.size == nil)
    r.record("size", outcome.size as Any?)
    r.record("scale", outcome.scale as Any?)
    r.record("orientation", outcome.orientation as Any?)
}
