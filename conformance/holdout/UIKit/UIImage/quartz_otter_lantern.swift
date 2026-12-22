// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_quartz_otter_lantern(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        var result: [String: Any] = [
            "size": [Double(image.size.width), Double(image.size.height)], "scale": Double(image.scale),
            "orientation": image.imageOrientation.rawValue
        ]
        if let cg = image.cgImage {
            result["pixels"] = [cg.width, cg.height]
            result["bits"] = cg.bitsPerComponent
            result["pixelBits"] = cg.bitsPerPixel
            result["alpha"] = Int(cg.alphaInfo.rawValue)
            result["bitmap"] = Int(cg.bitmapInfo.rawValue)
            result["space"] = (cg.colorSpace?.name).map { $0 as String } ?? ""
            result["model"] = Int(cg.colorSpace?.model.rawValue ?? -1)
        }
        return result
    }
    // Stored pixels well inside each quadrant and near each corner.
    func samples(_ image: UIImage) -> [[Double]] {
        guard let cg = image.cgImage, cg.width >= 8, cg.height >= 8, cg.width <= 256, cg.height <= 256,
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let w = cg.width, h = cg.height
        let points = [(w/4, h/4), (3*w/4, h/4), (w/4, 3*h/4), (3*w/4, 3*h/4),
                      (2, 2), (w-3, 2), (2, h-3), (w-3, h-3)]
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    let file0 = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,20,0,0,0,12,
        8,2,0,0,0,237,110,10,172,0,0,0,41,73,68,65,84,120,218,99,188,100,35,194,
        128,27,248,84,184,225,145,101,98,160,0,140,68,205,140,26,110,119,240,72,247,200,89,140,
        6,24,245,52,3,0,51,9,4,111,70,238,252,186,0,0,0,0,73,69,78,68,174,66,
        96,130
    ] as [UInt8])
    let file1 = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,30,0,0,0,18,
        8,2,0,0,0,195,144,249,142,0,0,0,48,73,68,65,84,120,218,99,188,100,35,194,
        64,52,240,169,112,35,94,49,19,3,205,192,168,209,163,70,15,152,209,140,26,110,119,136,
        87,221,35,103,49,26,214,163,70,143,108,163,1,241,15,4,123,245,98,190,64,0,0,0,
        0,73,69,78,68,174,66,96,130
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_quartz_otter_lantern")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("q@2x.png")) }
    catch { r.record("written q@2x.png", false); return }
    do { try file1.write(to: directory.appendingPathComponent("q@3x.png")) }
    catch { r.record("written q@3x.png", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q.png").path)
        r.record("q.png", image.map(row) as Any?)
        if let image { r.record("q.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q").path)
        r.record("q", image.map(row) as Any?)
        if let image { r.record("q samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q@2x.png").path)
        r.record("q@2x.png", image.map(row) as Any?)
        if let image { r.record("q@2x.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q@2x").path)
        r.record("q@2x", image.map(row) as Any?)
        if let image { r.record("q@2x samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q@3x.png").path)
        r.record("q@3x.png", image.map(row) as Any?)
        if let image { r.record("q@3x.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("q@3x").path)
        r.record("q@3x", image.map(row) as Any?)
        if let image { r.record("q@3x samples", samples(image), as: .sample) }
    }
}
