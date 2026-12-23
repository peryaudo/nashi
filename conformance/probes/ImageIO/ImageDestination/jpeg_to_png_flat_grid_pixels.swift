// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_jpeg_to_png_flat_grid_pixels(_ r: Recorder) {
    let width = 64, height = 64, cell = 16, columns = 4
    let colors: [[UInt8]] = [[12,34,56], [78,90,12], [134,56,178], [190,212,34], [222,111,11], [11,222,111], [111,11,222], [99,99,31], [31,99,99], [99,31,99], [240,120,160], [120,240,160], [160,120,240], [73,137,211], [211,73,137], [137,211,73]]
    var bytes: [UInt8] = []
    for y in 0..<height {
        for x in 0..<width {
            bytes.append(contentsOf: colors[(y / cell) * columns + x / cell])
        }
    }
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 24, bytesPerRow: width * 3, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let input = NSMutableData()
    guard let original = CGImageDestinationCreateWithData(input as CFMutableData, "public.jpeg" as CFString, 1, nil) else { r.record("inputCreated", false); return }
    let quality: [String: Any] = [String(describing: kCGImageDestinationLossyCompressionQuality): 1.0]
    CGImageDestinationAddImage(original, image, quality as CFDictionary)
    guard CGImageDestinationFinalize(original), let source = CGImageSourceCreateWithData(input as CFData, nil) else { r.record("inputCreated", false); return }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil) else { r.record("created", false); return }
    CGImageDestinationAddImageFromSource(destination, source, 0, nil)
    r.record("finalized", CGImageDestinationFinalize(destination))
    guard let output = CGImageSourceCreateWithData(data as CFData, nil), let decoded = CGImageSourceCreateImageAtIndex(output, 0, nil), let pixels = decoded.dataProvider?.data else { r.record("decoded", false); return }
    let raw = Array(pixels as Data)
    r.record("size", [decoded.width, decoded.height])
    r.record("layout", [decoded.bitsPerComponent, decoded.bitsPerPixel, Int(decoded.alphaInfo.rawValue)])
    var samples: [[UInt8]] = []
    for y in stride(from: cell / 2, to: decoded.height, by: cell) {
        for x in stride(from: cell / 2, to: decoded.width, by: cell) {
            let offset = y * decoded.bytesPerRow + x * decoded.bitsPerPixel / 8
            guard offset + 3 <= raw.count else { r.record("shortData", true); return }
            samples.append(Array(raw[offset..<offset + 3]))
        }
    }
    r.record("frame_0_provider", samples)
}
