// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_snapshot_equality(_ r: Recorder) {
    func make() -> (CGImage, CGImage) {
        let context = CGContext(data: nil, width: 2, height: 1, bitsPerComponent: 8, bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        for i in 0..<8 { bytes[i] = UInt8(i + 1) }
        return (context.makeImage()!, context.makeImage()!)
    }
    let (a, b) = make()
    r.record("equal", a == b)
    r.record("identical", a === b)
    r.record("bytes", a.dataProvider?.data.map { Array($0 as Data) })
}
