// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row;
// 8 bits, opaque, lossy quality 95, 4:2:0, NCLX 1/13/6 full range.
// The container rotates by a quarter turn clockwise (irot) and an Exif item holds orientation 6.
import Foundation
import CoreGraphics
import ImageIO
import UIKit
import ProbeKit

@MainActor
func probe_ImageIO_HEIC_orientation_rotation_and_exif(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAchtZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAABAAAANGlsb2MAAAAAREAAAgABAAAAAAHsAAEAAAAAAAABAQACAAAAAALtAAEAAAAAAAAAHgAAADhpaW5mAAAAAAACAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAAFWluZmUCAAABAAIAAEV4aWYAAAABB2lwcnAAAADmaXBjbwAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAQAAAAAEAAAAwAAAAAQAAAAAAAAAC////8AAAAAIAAAAJaXJvdAMAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAABlpcG1hAAAAAAAAAAEAAQaBAoMEBQYAAAAaaXJlZgAAAAAAAAAOY2RzYwACAAEAAQAAASdtZGF0AAAA/SgBrwa4ZBIz/nz///8kV+h/QoB26jT7yFjs367/ffia3//qK+oB+Hcm6FlhG/gqxP7TesuzV/msjWNI/f+SYAqMoc6nKD02NgJWn3E7M92Av/TMf/42dASJ+n/DP/8dS8i77+4P/vD1z5BwE97GC/msvxqJF+953Z8fWq4e5AsgG3yMbS8svIN0yajMLYhcFrvkJP2vu1oGhVFoDhtCWhHVO5AHJ+F/flS6ftXuszF4651dkk+E6shJI1UzlzhGQYSLXjV3D6nmZl52EIPQ4MM2P/JK5nAKdAGI2kCnHOqi7y7DCTHmL+7p3fLApvPv+Sstfo/R8fWu3/lDA8cAAAAATU0AKgAAAAgAAQESAAMAAAABAAYAAAAAAAA=")!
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
    func file(_ name: String, _ points: [(Double, Double)]) {
        let manager = FileManager.default
        let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(name)
        try? manager.removeItem(at: directory)
        defer { try? manager.removeItem(at: directory) }
        do {
            try manager.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: directory.appendingPathComponent("picture.heic"))
        } catch {
            r.record("written", false)
            return
        }
        let loaded = UIImage(contentsOfFile: directory.appendingPathComponent("picture.heic").path)
        r.record("ui_loaded", loaded != nil)
        guard let loaded else { return }
        r.record("ui_size", [Double(loaded.size.width), Double(loaded.size.height)])
        r.record("ui_scale", Double(loaded.scale))
        r.record("ui_orientation", loaded.imageOrientation.rawValue)
        guard let image = loaded.cgImage else {
            r.record("ui_cgImage", false)
            return
        }
        layout(image, "ui_cg")
        samples(image, "ui_samples", points)
    }
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    properties(source, 0, "source")
    if let image = CGImageSourceCreateImageAtIndex(source, 0, nil) {
        layout(image, "image")
        samples(image, "samples", quadrants)
    } else {
        r.record("decoded", false)
    }
    file("nashi_probe_heic_orientation_rotation_and_exif", quadrants)
}
