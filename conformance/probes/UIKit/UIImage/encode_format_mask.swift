// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_encode_format_mask(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    let provider = CGDataProvider(data: Data(repeating: 128,count: 40*24) as CFData)!
    guard let cg = CGImage(maskWidth: 40,height: 24,bitsPerComponent: 8,bitsPerPixel: 8,bytesPerRow: 40,
     provider: provider,decode: nil,shouldInterpolate: false) else { r.record("created", false); return }
    let image = UIImage(cgImage: cg)
    r.record("attributes", row(image))
    r.record("png", image.pngData() != nil)
    r.record("jpeg", image.jpegData(compressionQuality: 1) != nil)
}
