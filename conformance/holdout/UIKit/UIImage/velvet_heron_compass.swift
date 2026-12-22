// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_velvet_heron_compass(_ r: Recorder) {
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
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,10,0,14,3,
        1,17,0,2,17,1,3,17,1,255,196,0,20,0,1,0,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,7,255,196,0,35,16,0,0,4,4,7,1,0,0,0,0,0,0,
        0,0,0,0,0,1,2,3,4,5,17,82,6,21,53,97,116,145,178,209,255,196,0,24,
        1,0,2,3,0,0,0,0,0,0,0,0,0,0,0,0,0,7,8,3,5,9,255,196,
        0,44,17,0,2,1,2,3,3,13,1,0,0,0,0,0,0,0,0,1,2,3,0,5,
        4,6,17,7,33,49,22,24,53,54,82,83,115,116,145,146,178,179,209,211,255,218,0,12,
        3,1,0,2,17,3,17,0,63,0,40,149,226,40,37,204,224,208,77,63,85,62,217,21,
        82,87,22,226,27,134,194,115,21,131,9,45,219,19,52,6,56,21,164,96,173,33,98,168,
        11,16,1,140,13,116,27,181,32,107,196,138,41,95,118,175,102,205,118,172,77,135,7,20,
        171,46,42,55,133,11,42,5,13,42,148,82,196,59,16,160,176,212,133,39,78,0,157,212,
        139,152,177,106,250,47,160,95,202,92,39,101,189,7,237,45,124,223,243,55,127,7,186,79,
        229,67,18,93,98,3,146,215,178,15,254,126,234,165,211,203,207,245,53,89,229,222,152,194,
        120,177,252,197,43,12,201,166,178,191,255,217
    ] as [UInt8])
    let file1 = Data([
        255,216,255,224,0,16,74,70,73,70,0,1,1,0,0,1,0,1,0,0,255,219,0,67,
        0,3,2,2,2,2,2,3,2,2,2,3,3,3,3,4,6,4,4,4,4,4,8,6,
        6,5,6,9,8,10,10,9,8,9,9,10,12,15,12,10,11,14,11,9,9,13,17,13,
        14,15,16,16,17,16,10,12,18,19,18,16,19,15,16,16,16,255,219,0,67,1,3,3,
        3,4,3,4,8,4,4,8,16,11,9,11,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,20,0,32,3,
        1,17,0,2,17,1,3,17,1,255,196,0,21,0,1,1,0,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,7,255,196,0,30,16,0,1,1,9,0,0,0,0,0,0,0,
        0,0,0,0,0,0,162,1,2,4,5,20,21,83,84,209,255,196,0,24,1,1,1,1,
        1,1,0,0,0,0,0,0,0,0,0,0,0,0,8,7,9,6,255,196,0,33,17,0,
        1,2,4,7,0,0,0,0,0,0,0,0,0,0,0,0,3,6,23,84,163,211,2,4,
        21,83,161,209,210,255,218,0,12,3,1,0,2,17,3,17,0,63,0,154,24,57,104,0,
        10,25,161,156,122,0,17,11,228,211,105,14,240,173,224,163,22,70,170,215,10,206,45,60,
        103,41,165,224,95,38,155,72,119,130,10,49,100,106,173,112,69,167,140,229,52,188,21,186,
        216,156,169,97,3,107,153,253,206,48,244,123,56,58,202,146,168,181,193,91,19,149,44,26,
        230,127,115,140,61,8,58,202,146,168,181,194,44,117,48,193,128,5,136,228,233,98,128,15,
        255,217
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_velvet_heron_compass")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("w.jpg")) }
    catch { r.record("written w.jpg", false); return }
    do { try file1.write(to: directory.appendingPathComponent("w@2x.jpg")) }
    catch { r.record("written w@2x.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w.jpg").path)
        r.record("w.jpg", image.map(row) as Any?)
        if let image { r.record("w.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w").path)
        r.record("w", image.map(row) as Any?)
        if let image { r.record("w samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w@2x.jpg").path)
        r.record("w@2x.jpg", image.map(row) as Any?)
        if let image { r.record("w@2x.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w@2x").path)
        r.record("w@2x", image.map(row) as Any?)
        if let image { r.record("w@2x samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w@3x.jpg").path)
        r.record("w@3x.jpg", image.map(row) as Any?)
        if let image { r.record("w@3x.jpg samples", samples(image), as: .sample) }
    }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("w@3x").path)
        r.record("w@3x", image.map(row) as Any?)
        if let image { r.record("w@3x samples", samples(image), as: .sample) }
    }
}
