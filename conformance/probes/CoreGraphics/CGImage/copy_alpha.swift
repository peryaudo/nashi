// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_copy_alpha(_ r: Recorder) {
    let provider = CGDataProvider(data: Data((0..<10).map { UInt8($0 + 1) }) as CFData)!
    let source = CGImage(width: 3, height: 2, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 5, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.alphaOnly.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", source != nil)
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
