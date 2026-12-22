// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_jpeg_single_3x(_ r: Recorder) {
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
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,24,0,36,3,
        1,17,0,2,17,1,3,17,1,255,196,0,23,0,1,1,1,1,0,0,0,0,0,0,
        0,0,0,0,0,0,0,7,5,6,255,196,0,46,16,0,1,0,4,9,13,0,0,0,
        0,0,0,0,0,0,0,0,4,6,18,225,1,2,5,21,22,99,100,162,163,3,17,19,
        20,33,53,54,66,97,130,131,178,179,255,196,0,25,1,1,0,3,1,1,0,0,0,0,
        0,0,0,0,0,0,0,0,6,7,8,9,5,255,196,0,52,17,0,1,1,1,11,10,
        6,3,0,0,0,0,0,0,0,0,0,17,18,1,2,3,5,6,19,24,50,101,163,227,
        4,7,20,22,23,33,34,54,99,179,35,52,55,131,162,225,129,130,177,255,218,0,12,3,
        1,0,2,17,3,17,0,63,0,154,20,57,180,0,7,100,175,238,132,126,255,0,104,73,
        148,85,228,222,126,127,174,156,219,207,239,168,113,135,181,216,130,52,79,68,167,128,4,126,
        148,88,113,92,92,148,104,181,46,49,141,243,183,251,58,251,8,82,139,14,43,133,26,45,
        75,140,97,183,251,58,251,8,239,149,121,99,79,33,35,101,117,118,90,111,99,121,249,227,
        116,41,57,93,147,234,20,115,13,39,150,122,101,158,58,138,219,199,175,234,241,34,52,149,
        157,84,93,202,133,111,31,230,219,106,177,140,36,174,210,180,125,33,60,54,39,25,155,122,
        228,21,118,222,42,176,213,87,17,83,122,43,186,179,149,77,231,17,189,104,233,124,190,143,
        30,142,150,149,206,40,156,170,111,56,107,71,75,229,244,40,233,105,92,226,144,243,166,196,
        76,0,82,149,14,29,68,242,125,35,28,245,207,151,62,229,254,215,102,12,210,146,3,151,
        114,127,223,184,248,216,42,114,98,0,63,255,217
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_jpeg_single_3x")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("n@3x.jpg")) }
    catch { r.record("written n@3x.jpg", false); return }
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
