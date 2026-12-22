// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_file_damaged_png(_ r: Recorder) {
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
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,40,0,0,0,24,
        8,2,0,0,0,7,230,40,151,0,0,0,59,73,68,65,84,120,218,99,188,100,35,194,
        64,46,240,169,112,35,91,47,19,195
    ] as [UInt8])
    let file1 = Data([
        137,80,78,71,13,10,26,10,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,
        1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    ] as [UInt8])
    let manager = FileManager.default
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_file_damaged_png")
    try? manager.removeItem(at: directory)
    defer { try? manager.removeItem(at: directory) }
    do { try manager.createDirectory(at: directory, withIntermediateDirectories: true) }
    catch { r.record("directoryCreated", false); return }
    do { try file0.write(to: directory.appendingPathComponent("cut.png")) }
    catch { r.record("written cut.png", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("cut.png").path)
        r.record("cut", image.map(row) as Any?)
    }
    do { try file1.write(to: directory.appendingPathComponent("header.png")) }
    catch { r.record("written header.png", false); return }
    do {
        let image = UIImage(contentsOfFile: directory.appendingPathComponent("header.png").path)
        r.record("header", image.map(row) as Any?)
    }
}
