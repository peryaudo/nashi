// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_image_asset_sources(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    // A new directory that serves as a bundle holding one loose PNG file.
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_image_asset_sources")
    try? FileManager.default.removeItem(at: directory)
    defer { try? FileManager.default.removeItem(at: directory) }
    let file = directory.appendingPathComponent("image_asset_sources.png")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try UIImage(cgImage: bitmap(10, 8)).pngData()!.write(to: file)
    } catch { r.record("written", false); return }
    let bundle = Bundle(url: directory)!
    let images: [(String, UIImage?)] = [
        ("empty", UIImage()),
        ("cgImage", UIImage(cgImage: bitmap(10, 8))),
        ("data", UIImage(data: UIImage(cgImage: bitmap(10, 8)).pngData()!)),
        ("contentsOfFile", UIImage(contentsOfFile: file.path)),
        ("namedLoose", UIImage(named: "image_asset_sources", in: bundle, compatibleWith: nil)),
        ("system", UIImage(systemName: "star"))
    ]
    for (label, image) in images {
        r.record(label + "Made", image != nil)
        guard let image else { continue }
        r.record(label, image.imageAsset == nil)
        r.record(label + "RenderingModeCopy", image.withRenderingMode(.alwaysTemplate).imageAsset == nil)
        r.record(label + "TintCopy", image.withTintColor(.red).imageAsset == nil)
    }
}
