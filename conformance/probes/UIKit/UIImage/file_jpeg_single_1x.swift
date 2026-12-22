// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_jpeg_single_1x(_ r: Recorder) {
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
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,8,0,10,3,
        1,17,0,2,17,1,3,17,1,255,196,0,21,0,1,1,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,6,7,255,196,0,36,16,0,0,4,2,11,0,0,0,0,0,0,
        0,0,0,0,0,0,2,3,17,6,20,1,4,5,18,19,21,66,97,99,162,225,255,196,
        0,22,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,6,3,7,255,196,
        0,43,17,0,1,2,2,7,7,5,0,0,0,0,0,0,0,0,0,17,2,18,1,19,
        0,3,5,6,20,23,33,4,7,22,24,49,65,99,101,162,163,225,227,255,218,0,12,3,
        1,0,2,17,3,17,0,63,0,155,65,113,4,205,168,170,114,151,90,174,106,95,17,245,
        23,97,11,249,187,12,175,179,81,107,226,177,15,92,42,218,201,96,165,74,113,122,200,96,
        3,185,58,106,130,244,91,121,223,177,166,239,75,194,75,84,43,158,102,150,193,72,107,69,
        88,51,9,116,122,1,169,131,76,203,135,183,131,37,226,143,23,187,234,128,249,116,245,47,
        135,245,167,255,217
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_jpeg_single_1x")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("n.jpg")) }
    catch { r.record("written n.jpg", false); return }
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
