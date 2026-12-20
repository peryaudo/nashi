// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_invalid_data_cut_png_construction(_ r: Recorder) {
    // Pillow 10.2: 40x24, four RGB quadrants (210,60,20), (30,180,90), (40,70,220), (180,100,20).
    let bytes = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,40,0,0,0,24,
        8,2,0,0,0,7,230,40,151,0,0,0,63,73,68,65,84,120,156,99,188,100,35,194,
        64,46,240,169,112,35,91,47,19,217,58,41,4,163,22,143,90,60,106,241,168,197,67,207,
        98,70,13,183,59,100,107,238,145,179,32,91,239,200,11,234,81,139,71,45,30,181,120,212,
        98,178,1,0,145,43,4,135,177,188,146,48,0,0,0,0,73,69,78,68,174,66,96,130
    ])
    let image = UIImage(data: Data(bytes.prefix(bytes.count/2)))
    r.record("decoded", image != nil)
    guard let image else { return }
    r.record("size", [Double(image.size.width), Double(image.size.height)])
    r.record("scale", Double(image.scale))
    r.record("orientation", image.imageOrientation.rawValue)
    let cgImage = image.cgImage
    r.record("hasCGImage", cgImage != nil)
    guard let cgImage else { return }
    r.record("pixels", [cgImage.width, cgImage.height])
    let format: [String: Any] = [
        "bits": cgImage.bitsPerComponent,
        "pixelBits": cgImage.bitsPerPixel,
        "alpha": cgImage.alphaInfo.rawValue,
        "bitmap": cgImage.bitmapInfo.rawValue,
        "space": (cgImage.colorSpace?.name).map { $0 as String } ?? "",
        "model": cgImage.colorSpace?.model.rawValue ?? -1
    ]
    r.record("format", format)
}
