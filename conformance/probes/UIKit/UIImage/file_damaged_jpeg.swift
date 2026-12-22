// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_damaged_jpeg(_ r: Recorder) {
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
    let file0 = Data([
        255,216,255,224,0,16,74,70,73,70,0,1,1,0,0,1,0,1,0,0,255,219,0,67,
        0,3,2,2,2,2,2,3,2,2,2,3,3,3,3,4,6,4,4,4,4,4,8,6,
        6,5,6,9,8,10,10,9,8,9,9,10,12,15,12,10,11,14,11,9,9,13,17,13,
        14,15,16,16,17,16,10,12,18,19,18,16,19,15,16,16,16,255,219,0,67,1,3,3,
        3,4,3,4,8,4,4,8,16,11,9,11,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,
        16,16,16,16,16,16,16,16,16,16,16,16,16,16,255,192,0,17,8,0,24,0,40,3,
        1,17,0,2,17,1,3,17,1,255,196,0,22,0,1,1,1,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,6,7,255,196,0,42,16,0,1,0,5,10,7,0,0,0,0,
        0,0,0,0,0,0,0,6,18,20,21,225,5,7,17,22,99,100,131,162,163,194,19,36,
        49,66,68,69,97,255,196,0,24,1,1,0,3,1,0,0,0,0,0,0,0,0,0,0
    ] as [UInt8])
    let file1 = Data([
        255,216,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_damaged_jpeg")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("cut.jpg")) }
    catch { r.record("written cut.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("cut.jpg").path)
        r.record("cut", image.map(row) as Any?)
    }
    do { try file1.write(to: directory.appendingPathComponent("header.jpg")) }
    catch { r.record("written header.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("header.jpg").path)
        r.record("header", image.map(row) as Any?)
    }
}
