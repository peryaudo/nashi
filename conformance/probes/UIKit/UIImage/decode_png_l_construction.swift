// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_png_l_construction(_ r: Recorder) {
    // Pillow 10.2: 40x24, four RGB quadrants (210,60,20), (30,180,90), (40,70,220), (180,100,20).
    let bytes = Data([
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,40,0,0,0,24,
        8,0,0,0,0,173,239,224,28,0,0,0,38,73,68,65,84,120,156,99,76,97,192,4,
        146,88,196,152,176,136,97,5,163,10,7,171,66,150,87,88,4,249,233,98,245,168,66,58,
        43,4,0,30,154,1,168,50,103,211,78,0,0,0,0,73,69,78,68,174,66,96,130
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
