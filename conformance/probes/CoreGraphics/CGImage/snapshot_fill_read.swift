// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_snapshot_fill_read(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 32, alignment: 16)
    defer { memory.deallocate() }
    let bytes = memory.assumingMemoryBound(to: UInt8.self)
    for i in 0..<32 { bytes[i] = UInt8(i + 1) }
    let context = CGContext(data: nil, width: 3, height: 2, bitsPerComponent: 8, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let target = context.data!.assumingMemoryBound(to: UInt8.self)
    for i in 0..<32 { target[i] = UInt8(i + 1) }
    let image = context.makeImage()!
    r.record("before", image.dataProvider?.data.map { Array($0 as Data) })
    context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 3, height: 2))
    r.record("after", image.dataProvider?.data.map { Array($0 as Data) })
    withExtendedLifetime(context) {}
}
