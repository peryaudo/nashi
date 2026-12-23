// SPDX-License-Identifier: Apache-2.0
// CGImageDestination on the Nashi target (docs/spec/ImageIO/ImageDestination.md): a program writes files and
// looks at the samples read back and at the bytes of their blocks.
import XCTest

private let destinationProgram = #"""
    import Foundation
    import CoreGraphics
    import ImageIO

    func image(_ pixel: [UInt8], _ alpha: CGImageAlphaInfo, width: Int = 48, height: Int = 32) -> CGImage {
        let bytes = Array(repeating: pixel, count: width * height).flatMap { $0 }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: pixel.count * 8,
                       bytesPerRow: width * pixel.count, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let opaque = image([210, 35, 70], .none)
    func write(_ type: String, _ images: [CGImage], count: Int? = nil, _ properties: [String: Any]? = nil) -> (Bool, Data) {
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data as CFMutableData, type, count ?? images.count, nil)!
        for image in images { CGImageDestinationAddImage(destination, image, properties as CFDictionary?) }
        let finalized = CGImageDestinationFinalize(destination)
        return (finalized, data as Data)
    }
    func first(_ data: Data, _ index: Int = 0) -> (size: [Int], alpha: UInt32, pixel: [UInt8]) {
        let source = CGImageSourceCreateWithData(data as CFData, nil)!
        let image = CGImageSourceCreateImageAtIndex(source, index, nil)!
        let bytes = image.dataProvider!.data! as Data
        return ([image.width, image.height], image.alphaInfo.rawValue, Array(bytes.prefix(image.bitsPerPixel / 8)))
    }
    func near(_ a: [UInt8], _ b: [UInt8]) -> Bool { a.count == b.count && zip(a, b).allSatisfy { abs(Int($0) - Int($1)) <= 2 } }
    /// The bytes that follow the first occurrence of `mark`.
    func after(_ mark: String, _ data: Data, _ count: Int) -> [UInt8]? {
        let bytes = [UInt8](data), key = Array(mark.utf8)
        guard let start = bytes.indices.first(where: { bytes[$0...].starts(with: key) }) else { return nil }
        return Array(bytes[(start + key.count)...].prefix(count))
    }

    print("png", write("public.png", [opaque]).0, first(write("public.png", [opaque]).1))
    print("straight", first(write("public.png", [image([40, 180, 90, 128], .last)]).1).pixel)
    print("premultiplied", first(write("public.png", [image([90, 30, 55, 128], .premultipliedLast)]).1).pixel)
    let jpeg = first(write("public.jpeg", [opaque]).1)
    print("jpeg", jpeg.size, near(jpeg.pixel, [210, 35, 70, 255]))
    print("white", near(first(write("public.jpeg", [image([40, 180, 90, 0], .last)]).1).pixel, [255, 255, 255, 255]))
    print("background", near(first(write("public.jpeg", [image([40, 180, 90, 0], .last)],
        [kCGImageDestinationBackgroundColor: CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)]).1).pixel, [0, 0, 255, 255]))
    for limit in [24, 7, 100] {
        print("max", first(write("public.png", [opaque], [kCGImageDestinationImageMaxPixelSize: limit]).1).size)
    }
    print("huge", write("public.png", [opaque], [kCGImageDestinationImageMaxPixelSize: 1e9]).0)
    print("nan", write("public.jpeg", [opaque], [kCGImageDestinationLossyCompressionQuality: Double.nan,
                                                  kCGImageDestinationImageMaxPixelSize: Double.nan]).0)
    let excess = write("public.png", [opaque, opaque], count: 1)
    print("excess", excess.0, excess.1.count)
    print("none", write("public.png", [], count: 1).0, write("public.jpeg", [], count: 0).0)
    print("counts", CGImageDestinationCreateWithData(NSMutableData() as CFMutableData, "public.jpeg", 2, nil) == nil,
          CGImageDestinationCreateWithData(NSMutableData() as CFMutableData, "public.webp", 1, nil) == nil)

    let twice = NSMutableData(data: Data([1, 2, 3]))
    let destination = CGImageDestinationCreateWithData(twice as CFMutableData, "public.png", 1, nil)!
    print("emptied", twice.length)
    CGImageDestinationAddImage(destination, opaque, nil)
    let once = CGImageDestinationFinalize(destination)
    let written = twice.length
    CGImageDestinationAddImage(destination, opaque, nil)
    print("twice", once, written > 0, twice.length == written, CGImageDestinationFinalize(destination), twice.length)

    let source = CGImageSourceCreateWithData(write("public.png", [opaque]).1 as CFData, nil)!
    for index in [0, 1] {
        let data = NSMutableData()
        let copy = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg", 1, nil)!
        CGImageDestinationAddImageFromSource(copy, source, index, nil)
        print("source", CGImageDestinationFinalize(copy), data.length > 0)
    }

    // A source's properties are taken over, and a JPEG's pixels are kept unless a quality is asked for.
    let original = write("public.jpeg", [image([40, 180, 90], .none, width: 17, height: 9)],
        [kCGImagePropertyOrientation: 6, kCGImagePropertyDPIWidth: 144, kCGImagePropertyDPIHeight: 72,
         kCGImagePropertyPNGDictionary: [kCGImagePropertyPNGAuthor: "Writer"],
         kCGImageDestinationLossyCompressionQuality: 0.0]).1
    let gradient = write("public.jpeg", [CGImage(width: 64, height: 64, bitsPerComponent: 8, bitsPerPixel: 24,
        bytesPerRow: 192, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: 0),
        provider: CGDataProvider(data: Data((0..<12288).map { UInt8(($0 * 37) % 251) }) as CFData)!, decode: nil,
        shouldInterpolate: false, intent: .defaultIntent)!], [kCGImageDestinationLossyCompressionQuality: 0.0]).1
    func pixels(_ data: Data) -> Data {
        CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(data as CFData, nil)!, 0, nil)!.dataProvider!.data! as Data
    }
    func copy(_ data: Data, to type: String, _ properties: [String: Any]? = nil) -> Data {
        let result = NSMutableData()
        let copy = CGImageDestinationCreateWithData(result as CFMutableData, type, 1, nil)!
        CGImageDestinationAddImageFromSource(copy, CGImageSourceCreateWithData(data as CFData, nil)!, 0, properties as CFDictionary?)
        precondition(CGImageDestinationFinalize(copy))
        return result as Data
    }
    print("kept", pixels(copy(gradient, to: "public.jpeg")) == pixels(gradient),
          pixels(copy(gradient, to: "public.png")) == pixels(gradient),
          pixels(copy(gradient, to: "public.jpeg", [kCGImageDestinationLossyCompressionQuality: 0.1])) == pixels(gradient))
    let inherited = copy(original, to: "public.jpeg", [kCGImagePropertyOrientation: NSNull()])
    print("inherited", after("MM\0*\0\0\0\u{8}", inherited, 12) ?? [], after("JFIF\0", inherited, 7) ?? [],
          after("Writer", inherited, 1) != nil)
    let overridden = copy(original, to: "public.png", [kCGImagePropertyDPIWidth: 300, kCGImagePropertyDPIHeight: 150])
    print("overridden", after("pHYs", overridden, 9) ?? [], after("tEXtAuthor\0", overridden, 6) ?? [])

    // Images written in different sizes leave only the first.
    let uneven = NSMutableData()
    let both = CGImageDestinationCreateWithData(uneven as CFMutableData, "public.png", 2, nil)!
    CGImageDestinationAddImage(both, opaque, [kCGImageDestinationImageMaxPixelSize: 24] as CFDictionary)
    CGImageDestinationAddImage(both, opaque, nil)
    let finalized = CGImageDestinationFinalize(both)
    print("uneven", finalized, CGImageSourceGetCount(CGImageSourceCreateWithData(uneven as CFData, nil)!),
          first(uneven as Data).size)

    let animation = write("public.png", [opaque, image([25, 80, 220], .none)])
    let frames = CGImageSourceCreateWithData(animation.1 as CFData, nil)!
    print("frames", animation.0, CGImageSourceGetCount(frames), first(animation.1, 1).pixel)
    print("delay", after("fcTL", animation.1, 24).map { Array($0[20...]) } ?? [])

    let dpi: [String: Any] = [kCGImagePropertyDPIWidth: 300, kCGImagePropertyDPIHeight: 150]
    print("pHYs", after("pHYs", write("public.png", [opaque], dpi).1, 9) ?? [])
    print("JFIF", after("JFIF\0", write("public.jpeg", [opaque], dpi).1, 7) ?? [])
    // The Exif directory's first entry: tag 0x112 as a SHORT of one value, or, without an orientation,
    // the pointer to the Exif sub-directory (tag 0x8769) that every file has.
    for value in [6 as Any, 6.0 as Any] {
        print("orientation", after("MM\0*\0\0\0\u{8}", write("public.jpeg", [opaque], [kCGImagePropertyOrientation: value]).1, 12) ?? [])
    }
    let text: [String: Any] = [kCGImagePropertyPNGDictionary: [kCGImagePropertyPNGTitle: "Distinct"]]
    print("text", after("tEXtTitle\0", write("public.png", [opaque], text).1, 8) ?? [])

    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-destination-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appendingPathComponent("image")
    let toFile = CGImageDestinationCreateWithURL(file as CFURL, "public.png", 1, nil)!
    CGImageDestinationAddImage(toFile, opaque, nil)
    print("file", FileManager.default.fileExists(atPath: file.path), CGImageDestinationFinalize(toFile),
          first(try! Data(contentsOf: file)).size)
    print("parent", CGImageDestinationCreateWithURL(folder.appendingPathComponent("no/image") as CFURL, "public.png", 1, nil) == nil)
    """#

final class ImageDestinationTests: XCTestCase {
    func testWrittenFilesHoldWhatWasAdded() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile(destinationProgram, name: "image-destination", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.errors, "")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
        XCTAssertEqual(ran.output, """
            png true (size: [48, 32], alpha: 5, pixel: [210, 35, 70, 255])
            straight [20, 90, 45, 128]
            premultiplied [90, 30, 55, 128]
            jpeg [48, 32] true
            white true
            background true
            max [24, 16]
            max [7, 4]
            max [100, 66]
            huge false
            nan true
            excess false 0
            none false false
            counts true true
            emptied 0
            twice true true true false 0
            source true true
            source false false
            kept true true false
            inherited [0, 6, 1, 18, 0, 3, 0, 0, 0, 1, 0, 6] [1, 1, 0, 0, 144, 0, 72] true
            overridden [0, 0, 46, 35, 0, 0, 23, 18, 1] [87, 114, 105, 116, 101, 114]
            uneven true 1 [24, 16]
            frames true 2 [25, 80, 220, 255]
            delay [0, 100, 3, 232]
            pHYs [0, 0, 46, 35, 0, 0, 23, 18, 1]
            JFIF [1, 1, 0, 1, 44, 0, 150]
            orientation [0, 2, 1, 18, 0, 3, 0, 0, 0, 1, 0, 6]
            orientation [0, 1, 135, 105, 0, 4, 0, 0, 0, 1, 0, 0]
            text [68, 105, 115, 116, 105, 110, 99, 116]
            file false true [48, 32]
            parent true

            """)
    }
}
