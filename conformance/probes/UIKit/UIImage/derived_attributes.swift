// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_derived_attributes(_ r: Recorder) {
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
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    let cg = bitmap()
    let image = UIImage(cgImage: cg, scale: 2, orientation: .right)
     .resizableImage(withCapInsets: UIEdgeInsets(top: 2,left: 3,bottom: 4,right: 5), resizingMode: .stretch)
     .withAlignmentRectInsets(UIEdgeInsets(top: 1,left: 2,bottom: 3,right: 4))
     .withRenderingMode(.alwaysTemplate)
    let copies = [image, image.withTintColor(.purple), image.withTintColor(.purple, renderingMode: .alwaysOriginal),
     image.withRenderingMode(.automatic), image.withHorizontallyFlippedOrientation(), image.withAlignmentRectInsets(.zero),
     image.resizableImage(withCapInsets: .zero), image.resizableImage(withCapInsets: .zero, resizingMode: .tile)]
    for (i,copy) in copies.enumerated() {
     r.record("row_\(i)", row(copy))
     r.record("same_\(i)", copy.cgImage === cg)
    }
}
