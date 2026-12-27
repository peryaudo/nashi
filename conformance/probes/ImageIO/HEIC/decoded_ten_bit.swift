// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row, scaled to 10 bits;
// opaque, NCLX 1/13/6 full range.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_HEIC_decoded_ten_bit(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAXxtZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAABAAAAImlsb2MAAAAAREAAAQABAAAAAAGgAAEAAAAAAAAAewAAACNpaW5mAAAAAAABAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAA/GlwcnAAAADcaXBjbwAAAHVodmNDAQQIAAAAAAAAAAAAHvAA/P36+gAADwMgAAEAF0ABDAH//wQIAAADAJ24AAADAAAeugJAIQABACpCAQEECAAAAwCduAAAAwAAHqAggQTZbq5Ka5uAhoMCAAADAAIAAAMAAhAiAAEABkQBwXPAiQAAABRpc3BlAAAAAAAAAEAAAABAAAAAKGNsYXAAAABAAAAAAQAAADAAAAABAAAAAAAAAAL////wAAAAAgAAABNjb2xybmNseAABAA0ABoAAAAAQcGl4aQAAAAADCgoKAAAAGGlwbWEAAAAAAAAAAQABBYECgwQFAAAAg21kYXQAAAB3KAGvBrhkEjP+fP///yRX6H9DmnbqNPvIWOzfrv99+KD3/+okRuzuJuOeszz3C/7hH/9AMcsX3av/VOnxvVf+GaLHoo7td40VHeRU5V6zJsKSlssM8soxKaVuLyEzykCkTB3EAFPUsMJgd98xxQBoWuBMirZybqQ=")!
    func properties(_ source: CGImageSource, _ index: Int, _ label: String) {
        let found = (CGImageSourceCopyPropertiesAtIndex(source, index, nil) as NSDictionary?) as? [String: Any]
        r.record(label + "_present", found != nil)
        let values = found ?? [:]
        r.record(label + "_width", (values[kCGImagePropertyPixelWidth as String] as? NSNumber)?.intValue)
        r.record(label + "_height", (values[kCGImagePropertyPixelHeight as String] as? NSNumber)?.intValue)
        r.record(label + "_depth", (values[kCGImagePropertyDepth as String] as? NSNumber)?.intValue)
        r.record(label + "_model", values[kCGImagePropertyColorModel as String] as? String)
        r.record(label + "_alpha", (values[kCGImagePropertyHasAlpha as String] as? NSNumber)?.boolValue)
        r.record(label + "_orientation", (values[kCGImagePropertyOrientation as String] as? NSNumber)?.intValue)
        r.record(label + "_profile", values[kCGImagePropertyProfileName as String] as? String)
        r.record(label + "_namedSpace", values[kCGImagePropertyNamedColorSpace as String] as? String)
        r.record(label + "_primary", (values[kCGImagePropertyPrimaryImage as String] as? NSNumber)?.intValue)
    }
    func layout(_ image: CGImage, _ label: String) {
        r.record(label + "_size", [image.width, image.height])
        r.record(label + "_bits", [image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
        r.record(label + "_alphaInfo", Int(image.alphaInfo.rawValue))
        r.record(label + "_bitmapInfo", Int(image.bitmapInfo.rawValue))
        r.record(label + "_space", image.colorSpace?.name.map { $0 as String })
        r.record(label + "_spaceModel", image.colorSpace.map { Int($0.model.rawValue) })
    }
    // The image drawn at its own pixel size into premultiplied 8-bit sRGB; points are
    // fractions of the width and height, from the top left.
    func samples(_ image: CGImage, _ label: String, _ points: [(Double, Double)]) {
        let w = image.width, h = image.height
        guard w > 0, h > 0, w <= 256, h <= 256, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else {
            r.record(label + "_drawn", false)
            return
        }
        context.interpolationQuality = .none
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label, points.map { point in
            let x = Int(point.0 * Double(w)), y = Int(point.1 * Double(h))
            return (0..<4).map { Double(bytes[y * w * 4 + x * 4 + $0]) / 255 }
        }, as: .sample)
        withExtendedLifetime(context) {}
    }
    let quadrants = [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)]
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    properties(source, 0, "source")
    guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        r.record("decoded", false)
        return
    }
    r.record("decoded", true)
    layout(image, "image")
    samples(image, "samples", quadrants)
}
