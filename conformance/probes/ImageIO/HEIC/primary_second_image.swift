// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// a first image of 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row,
// and a second, primary one of 48 x 64, quadrants (30,180,190), (170,50,160), (240,130,20), (90,90,90).
import Foundation
import CoreGraphics
import ImageIO
import UIKit
import ProbeKit

@MainActor
func probe_ImageIO_HEIC_primary_second_image(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAoFtZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAACAAAANGlsb2MAAAAAREAAAgABAAAAAAKlAAEAAAAAAAABAQACAAAAAAOmAAEAAAAAAAAAwgAAADhpaW5mAAAAAAACAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAAFWluZmUCAAAAAAIAAGh2YzEAAAAB2mlwcnAAAAGyaXBjbwAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAQAAAAAEAAAAwAAAAAQAAAAAAAAAC////8AAAAAIAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAMAAAAAEAAABAAAAAAf////AAAAACAAAAAAAAAAIAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAACBpcG1hAAAAAAAAAAIAAQWBAoMEBQACBYYHiAkKAAABy21kYXQAAAD9KAGvBrhkEjP+fP///yRX6H9CgHbqNPvIWOzfrv99+Jrf/+or6gH4dyboWWEb+CrE/tN6y7NX+ayNY0j9/5JgCoyhzqcoPTY2AlafcTsz3YC/9Mx//jZ0BIn6f8M//x1LyLvv7g/+8PXPkHAT3sYL+ay/GokX73ndnx9arh7kCyAbfIxtLyy8g3TJqMwtiFwWu+Qk/a+7WgaFUWgOG0JaEdU7kAcn4X9+VLp+1e6zMXjrnV2ST4TqyEkjVTOXOEZBhIteNXcPqeZmXnYQg9DgwzY/8krmcAp0AYjaQKcc6qLvLsMJMeYv7und8sCm8+/5Ky1+j9Hx9a7f+UMDxwAAAL4oAa8GuGQSA/dr/3vzfv//8vrHC+o2a/Gdulj3t/zOCLvMFFQ5DFsEhHEUNzD/yDf0PRc7J2fsVjRL/isvbyETyOOi9VrdxauHBsvd+stkb+8/6+qGDpNHcNokdgwh3CjBwm2PzcpvgQ/oeCT47M8e59ff/3er1b8r72OjTFXRePjh1/5sYKAVsHKw1b+9wieo+hu5wUoNgvvPD6e5tQZ+Ao+f1fVur9VPkmfU+tKt90d/paA9M/vvKaTXspRg")!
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
    r.record("count", CGImageSourceGetCount(source))
    r.record("primaryIndex", CGImageSourceGetPrimaryImageIndex(source))
    for index in 0..<min(CGImageSourceGetCount(source), 2) {
        properties(source, index, "image\(index)")
    }
    file("nashi_probe_heic_primary_second_image", quadrants)
}
