// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_edge_eighths_colorDodge(_ r: Recorder) {
    let destinations: [Int] = [0, 1, 64, 128, 191, 254, 255]
    let sources: [Int] = [0, 1, 64, 128, 191, 254, 255]
    let eighths: [Int] = [1, 2, 3, 4, 5, 6, 7]
    let sourceAlphas: [CGFloat] = [1, 0.6, 0.25]
    let columns = destinations.count * sources.count
    let rows = eighths.count * sourceAlphas.count
    let formats: [(String, CGImageAlphaInfo, Int, [Int])] = [("none", .none, 1, [255]),
                                                             ("premultipliedLast", .premultipliedLast, 2, [255, 128])]
    for operation in ["fill", "image"] {
        for (format, info, pixelBytes, destinationAlphas) in formats {
            for destinationAlpha in destinationAlphas {
                // One cell of two columns and one row for each combination; the left column is the edge.
                let c = CGContext(data: nil, width: 2 * columns, height: rows, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceGray(), bitmapInfo: info.rawValue)!
                c.interpolationQuality = .none
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                for row in 0..<rows {
                    for column in 0..<(2 * columns) {
                        let destination = destinations[column / 2 / sources.count]
                        let offset = row * c.bytesPerRow + column * pixelBytes
                        bytes[offset] = UInt8((destination * destinationAlpha + 127) / 255)
                        if pixelBytes == 2 { bytes[offset + 1] = UInt8(destinationAlpha) }
                    }
                }
                c.setBlendMode(.colorDodge)
                for (alphaIndex, sourceAlpha) in sourceAlphas.enumerated() {
                    for (eighthIndex, eighth) in eighths.enumerated() {
                        let row = alphaIndex * eighths.count + eighthIndex
                        var samples: [[Double]] = []
                        for column in 0..<columns {
                            let source = sources[column % sources.count]
                            let rect = CGRect(x: CGFloat(2 * column) + CGFloat(eighth) / 8, y: CGFloat(rows - 1 - row),
                                              width: 2 - CGFloat(eighth) / 8, height: 1)
                            if operation == "fill" {
                                c.setFillColor(gray: CGFloat(source) / 255, alpha: sourceAlpha)
                                c.fill(rect)
                            } else {
                                let alpha = Int((sourceAlpha * 255).rounded())
                                let gray = (source * alpha + 127) / 255
                                let pixel: [UInt8] = [UInt8(gray), UInt8(alpha)]
                                let provider = CGDataProvider(data: Data(pixel) as CFData)!
                                let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 16, bytesPerRow: 2,
                                                    space: CGColorSpaceCreateDeviceGray(),
                                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                                    provider: provider, decode: nil, shouldInterpolate: false,
                                                    intent: .defaultIntent)!
                                c.draw(image, in: rect)
                            }
                            let offset = row * c.bytesPerRow + 2 * column * pixelBytes
                            samples.append((0..<pixelBytes).map { Double(bytes[offset + $0]) / 255 })
                        }
                        // Cells are ordered by destination byte, then source byte.
                        r.record("\(operation) \(format) \(destinationAlpha) source \(Int(sourceAlpha * 100)) edge \(eighth)",
                                 samples, as: .sample)
                    }
                }
            }
        }
    }
}
