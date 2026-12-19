// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_equality_attributes(_ r: Recorder) {
    func bitmap(_ w: Int = 40, _ h: Int = 24, _ translucent: Bool = false) -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255],
                                 translucent ? [90, 50, 10, 128] : [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<h {
            for x in 0..<w { bytes += colors[(y < h/2 ? 0 : 2) + (x < w/2 ? 0 : 1)] }
        }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let cg = bitmap()
    let image = UIImage(cgImage: cg)
    let inset = UIEdgeInsets(top: 4,left: 4,bottom: 4,right: 4)
    let copies = [UIImage(cgImage: cg, scale: 2, orientation: .up),UIImage(cgImage: cg, scale: 1, orientation: .down),
     image.withRenderingMode(.alwaysOriginal),image.withTintColor(.red),image.resizableImage(withCapInsets: inset),
     image.resizableImage(withCapInsets: .zero, resizingMode: .stretch),image.withAlignmentRectInsets(inset),
     image.withHorizontallyFlippedOrientation().withHorizontallyFlippedOrientation()]
    for (i,copy) in copies.enumerated() { r.record("pair_\(i)", [image == copy,image.hash == copy.hash]) }
    let red = image.withTintColor(.red), blue = image.withTintColor(.blue), redAgain = image.withTintColor(.red)
    r.record("tints", [red == blue,red.hash == blue.hash,red == redAgain,red.hash == redAgain.hash])
}
