// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_presentation_size(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let cg = bitmap(24, 12)
    for scale in 1...3 {
        let size = UIImage(cgImage: cg, scale: CGFloat(scale), orientation: .up).preferredPresentationSizeForItemProvider
        r.record("scale\(scale)", [Double(size.width), Double(size.height)])
    }
    let images: [(String, UIImage?)] = [
        ("right", UIImage(cgImage: cg, scale: 2, orientation: .right)),
        ("system", UIImage(systemName: "star")),
        ("empty", UIImage())
    ]
    for (label, image) in images {
        guard let image else { r.record(label + "Made", false); continue }
        let size = image.preferredPresentationSizeForItemProvider
        r.record(label, [Double(size.width), Double(size.height)])
        r.record(label + "Size", [Double(image.size.width), Double(image.size.height)])
    }
}
