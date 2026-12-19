// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_snapshot_bgra_16(_ r: Recorder) {
    let context = CGContext(data: nil, width: 3, height: 2, bitsPerComponent: 8, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
    r.record("context", context != nil)
    guard let context, let memory = context.data else { return }
    let count = context.bytesPerRow * context.height
    let bytes = memory.assumingMemoryBound(to: UInt8.self)
    for i in 0..<count { bytes[i] = UInt8(truncatingIfNeeded: i + 1) }
    let image = context.makeImage()
    r.record("exists", image != nil)
    guard let image else { return }
    r.record("size", [image.width, image.height])
    r.record("layout", [image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
    r.record("contextStride", context.bytesPerRow)
    r.record("alpha", image.alphaInfo.rawValue)
    r.record("bitmap", image.bitmapInfo.rawValue)
    r.record("space", image.colorSpace?.model.rawValue)
    r.record("mask", image.isMask)
    r.record("interpolate", image.shouldInterpolate)
    r.record("intent", image.renderingIntent.rawValue)
    r.record("decodeNil", image.decode == nil)
    r.record("type", image.utType.map { $0 as String })
    let output = image.dataProvider?.data.map { Array($0 as Data) }
    r.record("count", output?.count)
    r.record("bytes", output)
}
