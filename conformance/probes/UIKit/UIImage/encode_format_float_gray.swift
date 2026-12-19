// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_encode_format_float_gray(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    let stride = (40*32+7)/8
    let data = Data(repeating: 64,count: stride*24)
    let provider = CGDataProvider(data: data as CFData)!
    guard let cg = CGImage(width: 40,height: 24,bitsPerComponent: 32,bitsPerPixel: 32,bytesPerRow: stride,
     space: CGColorSpaceCreateDeviceGray(),bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue | CGBitmapInfo.floatComponents.rawValue),
     provider: provider,decode: nil,shouldInterpolate: false,intent: .defaultIntent) else { r.record("created", false); return }
    let image = UIImage(cgImage: cg)
    r.record("attributes", row(image))
    r.record("png", image.pngData() != nil)
    r.record("jpeg", image.jpegData(compressionQuality: 1) != nil)
}
