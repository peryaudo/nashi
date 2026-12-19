// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_encode_orientation_jpeg(_ r: Recorder) {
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
    func canvas(_ w: CGFloat, _ h: CGFloat, _ scale: CGFloat = 1, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = scale
        f.opaque = false
        f.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { draw($0.cgContext) }
    }
    func pixels(_ image: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = image.cgImage,
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    func quadrants(_ image: UIImage) -> [[Double]] {
        let w = Int(image.size.width * image.scale), h = Int(image.size.height * image.scale)
        guard w >= 8, h >= 8, w <= 128, h <= 128 else { return [] }
        let drawn = canvas(CGFloat(w+8), CGFloat(h+8)) { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        return pixels(drawn, [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4),(w+4,h/2),(w/2,h+4)])
    }
    let orientations: [UIImage.Orientation] = [.up,.down,.left,.right,.upMirrored,.downMirrored,.leftMirrored,.rightMirrored]
    func jpegHeader(_ data: Data) -> [String: Any] {
        let b = Array(data)
        var offset = 2
        var frame: [Int] = []
        var exif = false
        var density: [Int] = []
        while offset + 4 < b.count, b[offset] == 255 {
            let marker = b[offset+1]
            if marker == 218 || marker == 217 { break }
            let length = Int(b[offset+2])*256+Int(b[offset+3])
            guard length >= 2, offset+2+length <= b.count else { break }
            let payload = Array(b[(offset+4)..<(offset+2+length)])
            if marker == 224, payload.count >= 12, Array(payload.prefix(5)) == [74,70,73,70,0] {
                density = Array(payload[7..<12]).map(Int.init)
            }
            if marker == 225, Array(payload.prefix(6)) == [69,120,105,102,0,0] { exif = true }
            if [192,193,194].contains(marker), payload.count >= 6 {
                frame = payload.map(Int.init)
            }
            offset += 2+length
        }
        return ["frame": frame, "exif": exif, "density": density]
    }
    for orientation in orientations {
     let image = UIImage(cgImage: bitmap(40,24,true), scale: 2, orientation: orientation)
     if let data = image.jpegData(compressionQuality: 1), let copy = UIImage(data: data) {
      r.record("header_\(orientation.rawValue)", jpegHeader(data))
          r.record("row_\(orientation.rawValue)", row(copy))
      r.record("samples_\(orientation.rawValue)", quadrants(copy), as: .sample)
     } else { r.record("nil_\(orientation.rawValue)", true) }
    }
}
