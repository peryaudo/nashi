// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_copy_alpha_snapshot(_ r: Recorder) {
    let context = CGContext(data: nil, width: 3, height: 2, bitsPerComponent: 8, bytesPerRow: 5, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
    r.record("contextExists", context != nil)
    if let context, let memory = context.data {
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        for i in 0..<(context.bytesPerRow * context.height) {
            bytes[i] = UInt8(i + 1)
        }
    }
    let source = context?.makeImage()
    r.record("sourceAlpha", source?.alphaInfo.rawValue)
    r.record("sourceExists", source != nil)
    if let source {
        r.record("sourceSize", [source.width, source.height])
        r.record("sourceLayout", [source.bitsPerComponent, source.bitsPerPixel, source.bytesPerRow])
        r.record("sourceBitmap", source.bitmapInfo.rawValue)
        r.record("sourceByteOrder", source.byteOrderInfo.rawValue)
        r.record("sourcePixelFormat", source.pixelFormatInfo.rawValue)
        r.record("sourceSpaceModel", source.colorSpace?.model.rawValue)
        r.record("sourceSpaceName", source.colorSpace?.name.map { $0 as String })
        r.record("sourceSpaceComponents", source.colorSpace?.numberOfComponents)
        r.record("sourceMask", source.isMask)
        r.record("sourceDecodeNil", source.decode == nil)
        if let decode = source.decode {
            let components = source.isMask ? 1 : source.colorSpace?.numberOfComponents
            if let components {
                r.record("sourceDecode", UnsafeBufferPointer(start: decode, count: 2 * components).map { Double($0) })
            }
        }
        r.record("sourceInterpolate", source.shouldInterpolate)
        r.record("sourceIntent", source.renderingIntent.rawValue)
        r.record("sourceType", source.utType.map { $0 as String })
        let bytes = source.dataProvider?.data.map { Array($0 as Data) }
        r.record("sourceCount", bytes?.count)
        r.record("sourceBytes", bytes)
    }
    let image = source?.copy(colorSpace: CGColorSpaceCreateDeviceGray())
    r.record("exists", image != nil)
    guard let image else { return }
    r.record("size", [image.width, image.height])
    r.record("layout", [image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
    r.record("alpha", image.alphaInfo.rawValue)
    r.record("bitmap", image.bitmapInfo.rawValue)
    r.record("byteOrder", image.byteOrderInfo.rawValue)
    r.record("pixelFormat", image.pixelFormatInfo.rawValue)
    r.record("spaceModel", image.colorSpace?.model.rawValue)
    r.record("spaceName", image.colorSpace?.name.map { $0 as String })
    r.record("mask", image.isMask)
    r.record("interpolate", image.shouldInterpolate)
    r.record("intent", image.renderingIntent.rawValue)
    r.record("type", image.utType.map { $0 as String })
    let bytes = image.dataProvider?.data.map { Array($0 as Data) }
    r.record("count", bytes?.count)
    r.record("bytes", bytes)
}
