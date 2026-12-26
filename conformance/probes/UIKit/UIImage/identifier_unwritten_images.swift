// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_identifier_unwritten_images(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    // A new directory that serves as a bundle holding one loose PNG file.
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_identifier_unwritten_images")
    try? FileManager.default.removeItem(at: directory)
    defer { try? FileManager.default.removeItem(at: directory) }
    let file = directory.appendingPathComponent("identifier_unwritten_images.png")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try UIImage(cgImage: bitmap(10, 8)).pngData()!.write(to: file)
    } catch { r.record("written", false); return }
    let bundle = Bundle(url: directory)!
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let images: [(String, UIImage?)] = [
        ("empty", UIImage()),
        ("cgImage", UIImage(cgImage: bitmap(10, 8))),
        ("data", UIImage(data: UIImage(cgImage: bitmap(10, 8)).pngData()!)),
        ("renderer", UIGraphicsImageRenderer(size: CGSize(width: 10, height: 8), format: format).image { _ in }),
        ("contentsOfFile", UIImage(contentsOfFile: file.path)),
        ("namedLoose", UIImage(named: "identifier_unwritten_images", in: bundle, compatibleWith: nil)),
        ("system", UIImage(systemName: "star"))
    ]
    for (label, image) in images {
        r.record(label + "Made", image != nil)
        if let image { r.record(label, image.accessibilityIdentifier as Any?) }
    }
}
