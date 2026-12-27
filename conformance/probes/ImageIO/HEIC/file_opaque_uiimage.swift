// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row;
// 8 bits, opaque, lossy quality 95, 4:2:0, NCLX 1/13/6 full range.
import Foundation
import CoreGraphics
import ImageIO
import UIKit
import ProbeKit

@MainActor
func probe_ImageIO_HEIC_file_opaque_uiimage(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAX1tZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAABAAAAImlsb2MAAAAAREAAAQABAAAAAAGhAAEAAAAAAAABAQAAACNpaW5mAAAAAAABAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAA/WlwcnAAAADdaXBjbwAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAQAAAAAEAAAAwAAAAAQAAAAAAAAAC////8AAAAAIAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAABhpcG1hAAAAAAAAAAEAAQWBAoMEBQAAAQltZGF0AAAA/SgBrwa4ZBIz/nz///8kV+h/QoB26jT7yFjs367/ffia3//qK+oB+Hcm6FlhG/gqxP7TesuzV/msjWNI/f+SYAqMoc6nKD02NgJWn3E7M92Av/TMf/42dASJ+n/DP/8dS8i77+4P/vD1z5BwE97GC/msvxqJF+953Z8fWq4e5AsgG3yMbS8svIN0yajMLYhcFrvkJP2vu1oGhVFoDhtCWhHVO5AHJ+F/flS6ftXuszF4651dkk+E6shJI1UzlzhGQYSLXjV3D6nmZl52EIPQ4MM2P/JK5nAKdAGI2kCnHOqi7y7DCTHmL+7p3fLApvPv+Sstfo/R8fWu3/lDA8c=")!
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
    file("nashi_probe_heic_file_opaque_uiimage", quadrants)
}
