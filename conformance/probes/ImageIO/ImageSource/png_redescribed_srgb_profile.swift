// SPDX-License-Identifier: Apache-2.0
// 8-bit RGB PNG made on Linux with the profile in an iCCP chunk.
// Invented pixels, 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30),
// row by row. The profile is a generated ICC 2.1 sRGB matrix profile (D50 colorants, one curv
// table of 1024 entries) with the description `Nashi generated sample`, built as in the probe
// CoreGraphics/ColorSpaces/icc_redescribed_srgb.
import CoreGraphics
import Foundation
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_png_redescribed_srgb_profile(_ r: Recorder) {
    let files = [
        ("profile", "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"),
    ]
    for (label, encoded) in files {
        guard let data = Data(base64Encoded: encoded),
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            r.record(label + "_decoded", false)
            continue
        }
        r.record(label + "_decoded", true)
        r.record(label + "_space", image.colorSpace?.name.map { $0 as String })
        let found = (CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as NSDictionary?) as? [String: Any]
        r.record(label + "_profileName", found?[kCGImagePropertyProfileName as String] as? String)
        // The image drawn at its own pixel size into premultiplied 8-bit sRGB; the four
        // samples are the centers of the quadrants, row by row from the top left.
        let w = image.width, h = image.height
        guard w == 64, h == 48, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let memory = context.data else {
            r.record(label + "_drawn", false)
            continue
        }
        context.interpolationQuality = .none
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let bytes = memory.assumingMemoryBound(to: UInt8.self)
        r.record(label + "_samples", [(16, 12), (48, 12), (16, 36), (48, 36)].map { point in
            (0..<4).map { Double(bytes[point.1 * w * 4 + point.0 * 4 + $0]) / 255 }
        }, as: .sample)
        withExtendedLifetime(context) {}
    }
}
