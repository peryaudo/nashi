// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_sapphire_ocean_wave(_ r: Recorder) {
    let provider = CGDataProvider(data: Data((0..<96).map { UInt8($0 + 1) }) as CFData)!
    let source = CGImage(width: 5, height: 4, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 24, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    let image = source?.cropping(to: CGRect(x: 1, y: 1, width: 4, height: 3))?.cropping(to: CGRect(x: 0, y: 1, width: 3, height: 2))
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
