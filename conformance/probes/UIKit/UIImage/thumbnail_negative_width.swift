// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_thumbnail_negative_width(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        var result: [String: Any] = [
            "size": [Double(image.size.width), Double(image.size.height)], "scale": Double(image.scale),
            "orientation": image.imageOrientation.rawValue
        ]
        if let cg = image.cgImage {
            result["pixels"] = [cg.width, cg.height]
            result["bits"] = cg.bitsPerComponent
            result["pixelBits"] = cg.bitsPerPixel
            result["alpha"] = Int(cg.alphaInfo.rawValue)
            result["bitmap"] = Int(cg.bitmapInfo.rawValue)
            result["space"] = (cg.colorSpace?.name).map { $0 as String } ?? ""
            result["model"] = Int(cg.colorSpace?.model.rawValue ?? -1)
        }
        return result
    }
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
    let source = UIImage(cgImage: bitmap(), scale: 1, orientation: .up)
    r.record("thumbnail", source.preparingThumbnail(of: CGSize(width: -20, height: 12)).map(row) as Any?)
}
