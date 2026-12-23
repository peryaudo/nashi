// SPDX-License-Identifier: Apache-2.0
import ImageIO
import SwiftUI
import UIKit

// Logs the quantization tables and sampling factors of the JPEG files that ImageIO and UIImage
// write, over the qualities from 0 to 1 and without one; then those of CMYK images, and which
// images get an embedded thumbnail.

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

func file(_ image: CGImage, _ quality: Double?, thumbnail: Bool) -> Data? {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil)
    else { return nil }
    var properties: [String: Any] = [:]
    if let quality { properties[kCGImageDestinationLossyCompressionQuality as String] = quality }
    if thumbnail { properties[kCGImageDestinationEmbedThumbnail as String] = true }
    CGImageDestinationAddImage(destination, image, properties as CFDictionary)
    guard CGImageDestinationFinalize(destination) else { return nil }
    return data as Data
}

func written(_ image: CGImage, _ quality: Double?) -> String {
    file(image, quality, thumbnail: false).map(describe) ?? "not written"
}

// The JPEG that an APP segment before the first scan holds: its frame size, frame header and tables.
func embedded(_ data: Data) -> String {
    let bytes = [UInt8](data)
    var at = 2
    while at + 3 < bytes.count, bytes[at] == 0xff, bytes[at + 1] != 0xda {
        let marker = bytes[at + 1]
        let end = at + 2 + Int(bytes[at + 2]) << 8 + Int(bytes[at + 3])
        guard end <= bytes.count else { return "short segment at \(at)" }
        if marker >= 0xe0 && marker <= 0xef {
            for start in (at + 4)..<max(at + 4, end - 2)
            where bytes[start] == 0xff && bytes[start + 1] == 0xd8 && bytes[start + 2] == 0xff {
                let inner = Array(bytes[start..<end])
                return "APP\(marker - 0xe0) \(size(inner)) \(describe(Data(inner)))"
            }
        }
        at = end
    }
    return "none"
}

// Width x height of the frame.
func size(_ bytes: [UInt8]) -> String {
    var at = 2
    while at + 8 < bytes.count, bytes[at] == 0xff {
        if bytes[at + 1] >= 0xc0 && bytes[at + 1] <= 0xc2 {
            return "\(Int(bytes[at + 7]) << 8 + Int(bytes[at + 8]))x\(Int(bytes[at + 5]) << 8 + Int(bytes[at + 6]))"
        }
        at += 2 + Int(bytes[at + 2]) << 8 + Int(bytes[at + 3])
    }
    return "no frame"
}

// One color all over, or a pattern that changes at every pixel.
func cmykImage(_ width: Int, _ height: Int, pattern: Bool = false) -> CGImage {
    var bytes: [UInt8] = []
    for y in 0..<height {
        for x in 0..<width {
            bytes += pattern
                ? [UInt8((x * 19 + y * 7) % 256), UInt8((x * 3 + y * 23) % 256), UInt8((x * 11 + y * 13) % 256),
                   UInt8((x * 5 + y * 17) % 256)]
                : [20, 140, 80, 40]
        }
    }
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                   space: CGColorSpaceCreateDeviceCMYK(),
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                   provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                   shouldInterpolate: false, intent: .defaultIntent)!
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
    logCMYK(qualities)
    logThumbnails()
}

func logCMYK(_ qualities: [Double]) {
    let flat = cmykImage(48, 32)
    log("cmyk io unset: \(written(flat, nil))")
    for quality in qualities { log("cmyk io \(quality): \(written(flat, quality))") }
    for quality in qualities { log("cmyk uikit \(quality): \(encoded(flat, quality))") }
    let pattern = cmykImage(321, 243, pattern: true)
    log("cmyk-pattern io unset: \(written(pattern, nil))")
    for quality in [0, 0.25, 0.5, 0.75, 0.9, 0.99, 1] {
        log("cmyk-pattern io \(quality): \(written(pattern, quality))")
    }
}

func logThumbnails() {
    let sizes = [(48, 32), (160, 120), (161, 120), (200, 150), (240, 180), (319, 240), (320, 240), (321, 240),
                 (360, 270), (400, 300), (480, 360), (560, 420), (639, 480), (640, 480), (800, 600),
                 (240, 320), (480, 640), (640, 100), (100, 640), (321, 100), (1280, 960)]
    for (width, height) in sizes {
        for (name, pattern) in [("flat", false), ("pattern", true)] {
            let data = file(image(width, height, pattern: pattern), nil, thumbnail: true)
            log("thumbnail \(name) \(width)x\(height) unset: \(data.map(embedded) ?? "not written")")
        }
    }
    for (width, height) in [(320, 240), (640, 480)] {
        for quality in [0, 0.5, 1.0] {
            let data = file(image(width, height), quality, thumbnail: true)
            log("thumbnail flat \(width)x\(height) \(quality): \(data.map(embedded) ?? "not written")")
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
