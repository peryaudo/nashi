// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_on_bitmap(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    func bitmap() -> UIImage {
        let bytes = [UInt8](repeating: 255, count: 12 * 8 * 4)
        let cg = CGImage(width: 12, height: 8, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    func sizes(_ v: UIImageView) -> [Any] {
        let i = v.intrinsicContentSize
        let f = v.sizeThatFits(CGSize(width: 10, height: 10))
        return [size(i), size(f), size(v.frame.size)]
    }

    let v = UIImageView(image: bitmap())
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 60)
    r.record("bitmap", sizes(v))
    v.image = sym("trash")
    r.record("symbol", sizes(v))
    v.image = bitmap()
    r.record("back", sizes(v))
}
