// SPDX-License-Identifier: Apache-2.0
import ImageIO
import SwiftUI
import UIKit

// Logs the quantization tables and sampling factors of the JPEG files that ImageIO and UIImage
// write, over the qualities from 0 to 1 and without one.

func log(_ text: String) {
    print("NASHI_LAUNCH: \(text)")
    fflush(nil)
}

func hex(_ byte: UInt8) -> String { String(format: "%02x", Int(byte)) }

// The frame header (SOF) and the tables (DQT) before the first scan, the values in the file's
// (zigzag) order. ITU-T T.81, B.2.
func describe(_ data: Data) -> String {
    let bytes = [UInt8](data)
    guard bytes.count > 2, bytes[0] == 0xff, bytes[1] == 0xd8 else { return "no SOI" }
    var frame = ""
    var tables: [Int: String] = [:]
    var at = 2
    while at + 1 < bytes.count {
        guard bytes[at] == 0xff else { return "no marker at \(at)" }
        let marker = bytes[at + 1]
        if marker == 0xff {
            at += 1
            continue
        }
        if marker == 0xda {
            let listed = tables.keys.sorted().map { "T\($0) \(tables[$0]!)" }
            return ([frame] + listed).joined(separator: " ")
        }
        guard at + 3 < bytes.count else { break }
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
                let start = next + 6 + 3 * index
                return "\(bytes[start]):\(bytes[start + 1] >> 4)x\(bytes[start + 1] & 15):\(bytes[start + 2])"
            }
            frame = "SOF\(marker - 0xc0) " + components.joined(separator: ",")
        }
        at = end
    }
    return "no scan"
}

// Quadrants of flat color, or a pattern that changes at every pixel.
func image(_ width: Int, _ height: Int, gray: Bool = false, pattern: Bool = false) -> CGImage {
    let colors: [[UInt8]] = [[210, 35, 70], [40, 180, 90], [25, 80, 220], [230, 170, 35]]
    var bytes: [UInt8] = []
    for y in 0..<height {
        for x in 0..<width {
            let quadrant = (x >= width / 2 ? 1 : 0) + (y >= height / 2 ? 2 : 0)
            let color = pattern
                ? [UInt8((x * 19 + y * 7) % 256), UInt8((x * 3 + y * 23) % 256), UInt8((x * 11 + y * 13) % 256)]
                : colors[quadrant]
            bytes.append(contentsOf: gray ? [color[0]] : color)
        }
    }
    let components = gray ? 1 : 3
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8 * components,
                   bytesPerRow: width * components,
                   space: gray ? CGColorSpaceCreateDeviceGray() : CGColorSpace(name: CGColorSpace.sRGB)!,
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                   provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                   shouldInterpolate: false, intent: .defaultIntent)!
}

func written(_ image: CGImage, _ quality: Double?) -> String {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil)
    else { return "not created" }
    let properties = quality.map { [kCGImageDestinationLossyCompressionQuality as String: $0] as CFDictionary }
    CGImageDestinationAddImage(destination, image, properties)
    guard CGImageDestinationFinalize(destination) else { return "not finalized" }
    return describe(data as Data)
}

func encoded(_ image: CGImage, _ quality: Double) -> String {
    UIImage(cgImage: image).jpegData(compressionQuality: CGFloat(quality)).map(describe) ?? "nil"
}

func logTables() {
    let flat = image(48, 32)
    // Every hundredth, then values between two of them.
    let qualities = (0...100).map { Double($0) / 100 } + [0.001, 0.005, 0.015, 0.125, 0.495, 0.505, 0.995, 0.999]
    log("io unset: \(written(flat, nil))")
    for quality in qualities { log("io \(quality): \(written(flat, quality))") }
    for quality in qualities { log("uikit \(quality): \(encoded(flat, quality))") }
    // Whether the tables or the sampling follow the image.
    let others: [(String, CGImage)] = [
        ("pattern", image(640, 480, pattern: true)), ("small", image(1, 1)), ("odd", image(17, 9, pattern: true)),
        ("gray", image(48, 32, gray: true)),
    ]
    for (name, other) in others {
        log("\(name) io unset: \(written(other, nil))")
        for quality in [0, 0.1, 0.25, 0.5, 0.75, 0.9, 1] {
            log("\(name) io \(quality): \(written(other, quality))")
            log("\(name) uikit \(quality): \(encoded(other, quality))")
        }
    }
}

@main
struct JPEGTablesApp: App {
    init() {
        logTables()
    }

    var body: some Scene {
        WindowGroup {
            Color.clear.onAppear {
                print("NASHI_LAUNCH_ACTIVE")
                fflush(nil)
            }
        }
    }
}
