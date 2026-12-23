// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_apply_to_bitmap(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func bitmap() -> UIImage {
        let bytes = [UInt8](repeating: 255, count: 12 * 8 * 4)
        let cg = CGImage(width: 12, height: 8, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    for (label, image) in [("bitmap", bitmap()), ("empty", UIImage())] {
        let result = image.applyingSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: 34))
        r.record(label, ["present": result != nil, "identical": result === image, "equal": result == image,
                         "size": result.map { size($0.size) } ?? []] as [String: Any])
    }
}
