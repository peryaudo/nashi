// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_jpeg_single_2x(_ r: Recorder) {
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
        255,216,255,224,0,16,74,70,73,70,0,1,1,0,0,1,0,1,0,0,255,219,0,67,
        0,3,2,2,2,2,2,3,2,2,2,3,3,3,3,4,6,4,4,4,4,4,8,6,
        6,5,6,9,8,10,10,9,8,9,9,10,12,15,12,10,11,14,11,9,9,13,17,13,
        14,15,16,16,17,16,10,12,18,19,18,16,19,15,16,16,16,255,219,0,67,1,3,3,
        3,4,3,4,8,4,4,8,16,11,9,11,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,16,0,24,3,
        1,17,0,2,17,1,3,17,1,255,196,0,21,0,1,1,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,6,7,255,196,0,26,16,1,0,2,3,1,0,0,0,0,0,0,
        0,0,0,0,0,0,131,194,6,7,68,69,255,196,0,23,1,1,1,1,1,0,0,0,
        0,0,0,0,0,0,0,0,0,8,7,6,9,255,196,0,32,17,1,0,0,4,7,1,
        0,0,0,0,0,0,0,0,0,0,0,8,69,131,195,5,7,67,68,129,132,193,194,255,
        218,0,12,3,1,0,2,17,3,17,0,63,0,154,32,230,129,22,37,215,29,154,28,7,
        83,143,67,200,176,148,118,44,16,180,65,234,4,232,82,218,99,175,61,8,174,39,69,12,
        170,189,149,143,41,183,148,254,204,68,229,137,255,217
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_jpeg_single_2x")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("n@2x.jpg")) }
    catch { r.record("written n@2x.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n.jpg").path)
        r.record("n.jpg", image.map(row) as Any?)
        if let image { r.record("n.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n").path)
        r.record("n", image.map(row) as Any?)
        if let image { r.record("n samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@2x.jpg").path)
        r.record("n@2x.jpg", image.map(row) as Any?)
        if let image { r.record("n@2x.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@2x").path)
        r.record("n@2x", image.map(row) as Any?)
        if let image { r.record("n@2x samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@3x.jpg").path)
        r.record("n@3x.jpg", image.map(row) as Any?)
        if let image { r.record("n@3x.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("n@3x").path)
        r.record("n@3x", image.map(row) as Any?)
        if let image { r.record("n@3x samples", samples(image), as: .sample) }
    }
}
