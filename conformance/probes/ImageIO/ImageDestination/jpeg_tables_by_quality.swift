// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import UIKit
import ProbeKit

func probe_ImageIO_ImageDestination_jpeg_tables_by_quality(_ r: Recorder) {
    // The frame header (SOF) and the tables (DQT) before the first scan, the values in the
    // file's (zigzag) order. ITU-T T.81, B.2.
    func describe(_ bytes: [UInt8]) -> String {
        guard bytes.count > 2, bytes[0] == 0xff, bytes[1] == 0xd8 else { return "no SOI" }
        func hex(_ byte: UInt8) -> String {
            let digits = String(byte, radix: 16)
            return byte < 16 ? "0" + digits : digits
        }
        var frame = ""
        var tables: [Int: String] = [:]
        var at = 2
        while at + 3 < bytes.count {
            guard bytes[at] == 0xff else { return "no marker at \(at)" }
            let marker = bytes[at + 1]
            if marker == 0xff { at += 1; continue }
            if marker == 0xda {
                let listed = tables.keys.sorted().map { "T\($0) \(tables[$0]!)" }
                return ([frame] + listed).joined(separator: " ")
            }
            let end = at + 2 + Int(bytes[at + 2]) << 8 + Int(bytes[at + 3])
            guard end <= bytes.count else { return "short segment at \(at)" }
            var next = at + 4
            if marker == 0xdb {
                while next < end {
                    let wide = Int(bytes[next] >> 4), id = Int(bytes[next] & 15)
                    let length = 64 * (wide + 1)
                    guard next + 1 + length <= end else { return "short table at \(next)" }
                    tables[id] = "p\(wide) " + bytes[(next + 1)..<(next + 1 + length)].map(hex).joined()
                    next += 1 + length
                }
            } else if marker >= 0xc0 && marker <= 0xcf && marker != 0xc4 && marker != 0xc8 && marker != 0xcc {
                guard next + 6 <= end, next + 6 + 3 * Int(bytes[next + 5]) <= end else { return "short frame" }
                let components = (0..<Int(bytes[next + 5])).map { index -> String in
                    let entry = next + 6 + 3 * index
                    return "\(bytes[entry]):\(bytes[entry + 1] >> 4)x\(bytes[entry + 1] & 15):\(bytes[entry + 2])"
                }
                frame = "SOF\(marker - 0xc0) " + components.joined(separator: ",")
            }
            at = end
        }
        return "no scan"
    }
    func written(_ image: CGImage, _ quality: Double?, thumbnail: Bool = false) -> [UInt8]? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil)
        else { return nil }
        var properties: [String: Any] = [:]
        if let quality { properties[String(describing: kCGImageDestinationLossyCompressionQuality)] = quality }
        if thumbnail { properties[String(describing: kCGImageDestinationEmbedThumbnail)] = true }
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return [UInt8](data as Data)
    }
    func image(_ width: Int, _ height: Int, _ space: CGColorSpace, _ pixel: (Int, Int) -> [UInt8]) -> CGImage {
        var bytes: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width { bytes.append(contentsOf: pixel(x, y)) }
        }
        let components = bytes.count / (width * height)
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8 * components,
                       bytesPerRow: width * components, space: space,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let colors: [[UInt8]] = [[210, 35, 70], [40, 180, 90], [25, 80, 220], [230, 170, 35]]
    let quadrants = image(48, 32, CGColorSpace(name: CGColorSpace.sRGB)!) { x, y in
        colors[(x >= 24 ? 1 : 0) + (y >= 16 ? 2 : 0)]
    }
    for quality in [0, 0.25, 0.5, 0.75, 0.99, 0.991, 0.992, 0.993, 0.994, 0.995, 1] {
        r.record("io_\(quality)", written(quadrants, quality).map(describe))
        let encoded = UIImage(cgImage: quadrants).jpegData(compressionQuality: CGFloat(quality))
        r.record("uikit_\(quality)", encoded.map { describe([UInt8]($0)) })
    }
}
