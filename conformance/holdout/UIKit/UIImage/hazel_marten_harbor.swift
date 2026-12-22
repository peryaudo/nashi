// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_hazel_marten_harbor(_ r: Recorder) {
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
        16,16,16,16,16,16,16,16,16,16,16,16
    ] as [UInt8])
    let file1 = Data([
        110,111,116,32,97,110,32,105,109,97,103,101,32,97,116,32,97,108,108
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_hazel_marten_harbor")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("short.jpg")) }
    catch { r.record("written short.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("short.jpg").path)
        r.record("short", image.map(row) as Any?)
    }
    do { try file1.write(to: directory.appendingPathComponent("word.jpg")) }
    catch { r.record("written word.jpg", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("word.jpg").path)
        r.record("word", image.map(row) as Any?)
    }
}
