// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_encode_format_alpha_only(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    guard let context = CGContext(data: nil, width: 40, height: 24, bitsPerComponent: 8,
                                  bytesPerRow: 40, space: nil,
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.alphaOnly.rawValue)) else {
        r.record("created", false)
        return
    }
    context.setFillColor(gray: 1, alpha: 0.5)
    context.fill(CGRect(x: 0,y: 0,width: 40,height: 24))
    guard let cg = context.makeImage() else { r.record("created", false); return }
    r.record("alphaInfo", cg.alphaInfo.rawValue)
    r.record("isMask", cg.isMask)
    let image = UIImage(cgImage: cg)
    r.record("attributes", row(image))
    if let encoded = image.pngData() {
        let bytes = Array(encoded)
        r.record("header", Array(bytes.prefix(29)))
        var offset = 8
        var chunks = [String]()
        while offset+12 <= bytes.count {
            let length = bytes[offset..<offset+4].reduce(0) { $0*256+Int($1) }
            guard length <= bytes.count-offset-12 else { break }
            chunks.append(String(decoding: bytes[offset+4..<offset+8], as: UTF8.self))
            offset += length+12
        }
        r.record("chunks", chunks)
        r.record("repeat", encoded == image.pngData())
    } else { r.record("png", false) }
    r.record("jpeg", image.jpegData(compressionQuality: 1) != nil)
}
