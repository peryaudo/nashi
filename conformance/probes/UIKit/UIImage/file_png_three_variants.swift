// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_png_three_variants(_ r: Recorder) {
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
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,10,0,0,0,8,
        8,2,0,0,0,79,152,249,225,0,0,0,37,73,68,65,84,120,218,99,188,100,35,194,
        128,4,124,42,220,144,185,76,12,120,1,101,210,140,26,110,119,144,249,61,114,22,116,179,
        27,0,11,57,4,103,190,206,197,16,0,0,0,0,73,69,78,68,174,66,96,130
    ] as [UInt8])
    let file1 = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,24,0,0,0,16,
        8,2,0,0,0,131,70,40,194,0,0,0,45,73,68,65,84,120,218,99,188,100,35,194,
        64,8,248,84,184,17,84,195,196,64,37,48,106,208,80,52,136,81,195,237,14,65,69,61,
        114,22,163,129,61,106,16,62,0,0,219,190,4,119,97,5,176,160,0,0,0,0,73,69,
        78,68,174,66,96,130
    ] as [UInt8])
    let file2 = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,36,0,0,0,24,
        8,2,0,0,0,29,218,200,25,0,0,0,57,73,68,65,84,120,218,99,188,100,35,194,
        64,58,240,169,112,35,67,23,19,3,29,193,168,101,163,150,141,90,54,106,25,249,128,81,
        195,237,14,25,218,122,228,44,70,131,113,212,178,81,203,70,45,27,190,150,1,0,214,167,
        4,135,54,35,219,234,0,0,0,0,73,69,78,68,174,66,96,130
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_png_three_variants")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("n.png")) }
    catch { r.record("written n.png", false); return }
    do { try file1.write(to: directory.appendingPathComponent("n@2x.png")) }
    catch { r.record("written n@2x.png", false); return }
    do { try file2.write(to: directory.appendingPathComponent("n@3x.png")) }
    catch { r.record("written n@3x.png", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n.png").path)
        r.record("n.png", image.map(row) as Any?)
        if let image { r.record("n.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n").path)
        r.record("n", image.map(row) as Any?)
        if let image { r.record("n samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@2x.png").path)
        r.record("n@2x.png", image.map(row) as Any?)
        if let image { r.record("n@2x.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@2x").path)
        r.record("n@2x", image.map(row) as Any?)
        if let image { r.record("n@2x samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@3x.png").path)
        r.record("n@3x.png", image.map(row) as Any?)
        if let image { r.record("n@3x.png samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@3x").path)
        r.record("n@3x", image.map(row) as Any?)
        if let image { r.record("n@3x samples", samples(image), as: .sample) }
    }
}
