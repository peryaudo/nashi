// SPDX-License-Identifier: Apache-2.0
// 8-bit RGB PNG files made on Linux. `profile` has the profile in an iCCP chunk; `tagged`
// has an sRGB chunk and no profile.
// Invented pixels, 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30),
// row by row. The profile is a generated ICC 2.1 sRGB matrix profile (D50 colorants, one curv
// table of 1024 entries, description `sRGB IEC61966-2.1`), built as in the probe
// CoreGraphics/ColorSpaces/icc_generated_srgb.
import CoreGraphics
import Foundation
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_png_generated_srgb_profile(_ r: Recorder) {
    let files = [
        ("profile", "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"),
        ("tagged", "iVBORw0KGgoAAAANSUhEUgAAAEAAAAAwCAIAAAAuKetIAAAAAXNSR0IArs4c6QAAAFNJREFUeNrtzzENACAMADCUcO/m5kYnciYCMXhYsq9JDXRkRKu4u9UQEBAQEBAQEBAQEBAQEBAQECgF1slWL2crAQEBAQEBAQEBAQEBAQEBAYGSD05LWuLKMKrDAAAAAElFTkSuQmCC"),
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
