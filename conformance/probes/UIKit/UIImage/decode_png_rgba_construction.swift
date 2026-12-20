// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_png_rgba_construction(_ r: Recorder) {
    // Pillow 10.2: 40x24, four RGB quadrants (210,60,20), (30,180,90), (40,70,220), (180,100,20).
    let bytes = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,40,0,0,0,24,
        8,6,0,0,0,136,132,191,192,0,0,0,88,73,68,65,84,120,156,99,188,100,35,242,
        159,129,138,192,167,194,141,154,198,49,48,81,213,52,26,128,81,7,82,10,70,29,72,41,
        24,117,32,165,96,212,129,148,130,81,7,82,10,24,53,220,238,80,181,46,238,145,179,104,
        164,166,121,131,62,4,71,29,72,41,24,117,32,165,96,212,129,148,130,81,7,82,10,70,
        29,72,41,0,0,41,0,7,6,210,87,43,249,0,0,0,0,73,69,78,68,174,66,96,
        130
    ])
    let image = UIImage(data: bytes)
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
