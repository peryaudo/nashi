// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
internal import FoundationEssentials
internal import CNashiImageCodecs
internal import NashiRuntime

// APNG frames are ordinary compressed PNG images with their own rectangles.
// ImageSource memo U26–U27 records canvas composition and default exclusion.
struct PNGAnimation {
    struct Frame {
        let width: Int
        let height: Int
        let x: Int
        let y: Int
        let disposal: UInt8
        let blend: UInt8
        /// Seconds, as the frame control states them.
        let delay: Double
        var compressed: [Data] = []
    }
    let width: Int
    let height: Int
    let loopCount: Int
    private let header: Data
    private let sharedChunks: Data
    private let separateDefault: Bool
    let frames: [Frame]

    private static func integer(_ bytes: Data, _ offset: Int) -> Int {
        (0..<4).reduce(0) { ($0 << 8) | Int(bytes[offset + $1]) }
    }

    init?(_ data: Data) {
        guard data.count >= 33 else { return nil }
        let data = Data(data)
        var offset = 8
        var header = Data()
        var shared = Data()
        var frames: [Frame] = []
        var animated = false
        var loopCount = 0
        var sawImageData = false
        var separateDefault = false
        chunks: while offset <= data.count - 12 {
            let length = Self.integer(data, offset)
            guard length <= data.count - offset - 12 else { break }
            let kind = String(decoding: data[(offset + 4)..<(offset + 8)], as: UTF8.self)
            let body = data.subdata(in: (offset + 8)..<(offset + 8 + length))
            switch kind {
            case "IHDR":
                guard length == 13 else { return nil }
                header = body
            case "acTL":
                animated = length == 8
                if animated { loopCount = Self.integer(body, 4) }
            case "fcTL":
                guard animated, length == 26 else { return nil }
                // U20: a denominator of zero counts hundredths of a second.
                let numerator = Int(body[20]) << 8 | Int(body[21])
                let denominator = Int(body[22]) << 8 | Int(body[23])
                frames.append(Frame(width: Self.integer(body, 4), height: Self.integer(body, 8),
                                    x: Self.integer(body, 12), y: Self.integer(body, 16),
                                    disposal: body[24], blend: body[25],
                                    delay: Double(numerator) / Double(denominator == 0 ? 100 : denominator)))
            case "IDAT":
                sawImageData = true
                if frames.isEmpty { separateDefault = true }
                else { frames[frames.count - 1].compressed.append(body) }
            case "fdAT":
                guard length >= 4, !frames.isEmpty else { return nil }
                frames[frames.count - 1].compressed.append(body.subdata(in: 4..<body.count))
            case "IEND":
                break chunks
            default:
                if !sawImageData { shared.append(data.subdata(in: offset..<(offset + length + 12))) }
            }
            offset += length + 12
        }
        guard animated, header.count == 13, !frames.isEmpty else { return nil }
        let canvasWidth = Self.integer(header, 0)
        let canvasHeight = Self.integer(header, 4)
        guard canvasWidth > 0, canvasHeight > 0, frames.allSatisfy({
            $0.width > 0 && $0.height > 0 && $0.x <= canvasWidth - $0.width && $0.y <= canvasHeight - $0.height &&
            $0.disposal <= 2 && $0.blend <= 1
        }) else { return nil }
        width = canvasWidth
        height = canvasHeight
        self.loopCount = loopCount
        self.header = header
        sharedChunks = shared
        self.frames = frames
        self.separateDefault = separateDefault
    }

    private static func encoded(_ value: Int) -> Data {
        Data((0..<4).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) })
    }

    private static func chunk(_ kind: String, _ body: Data) -> Data {
        var payload = Data(kind.utf8)
        payload.append(body)
        let crc = payload.withUnsafeBytes { nashi_png_chunk_crc($0.bindMemory(to: UInt8.self).baseAddress, $0.count) }
        var result = encoded(body.count)
        result.append(payload)
        result.append(encoded(Int(crc)))
        return result
    }

    private func frameData(_ frame: Frame) -> Data {
        var frameHeader = header
        frameHeader.replaceSubrange(0..<4, with: Self.encoded(frame.width))
        frameHeader.replaceSubrange(4..<8, with: Self.encoded(frame.height))
        var data = Data([137,80,78,71,13,10,26,10])
        data.append(Self.chunk("IHDR", frameHeader))
        data.append(sharedChunks)
        for compressed in frame.compressed { data.append(Self.chunk("IDAT", compressed)) }
        data.append(Self.chunk("IEND", Data()))
        return data
    }

    // U27: when the default image is separate, index zero selects
    // the second animation frame if there is one. Other indices retain
    // their encoded animation index.
    func frameIndex(_ index: Int) -> Int {
        separateDefault ? max(index, min(1, frames.count - 1)) : index
    }

    func image(at index: Int) -> CGImage? {
        guard frames.indices.contains(index) else { return nil }
        let frameIndex = frameIndex(index)
        let (row, rowOverflow) = width.multipliedReportingOverflow(by: 4)
        let (size, sizeOverflow) = row.multipliedReportingOverflow(by: height)
        guard !rowOverflow, !sizeOverflow else { return nil }
        var canvas = Data(count: size)
        for number in 0...frameIndex {
            let frame = frames[number]
            guard let image = decodeSourceImage(frameData(frame), type: "public.png", straightAlpha: true),
                  let bytes = image.dataProvider?.nashiBytes else { return nil }
            guard image.bitsPerComponent == 8, image.bitsPerPixel == 32,
                  image.colorSpace?.model == .rgb else {
                nashiUnimplemented("CGImageSourceCreateImageAtIndex")
            }
            let previous = frame.disposal == 2 ? canvas : nil
            for y in 0..<frame.height {
                for x in 0..<frame.width {
                    let start = y * image.bytesPerRow + x * 4
                    let destination = (y + frame.y) * row + (x + frame.x) * 4
                    let alpha = image.alphaInfo == .noneSkipLast ? 255 : Int(bytes[start + 3])
                    if frame.blend == 0 {
                        for channel in 0..<3 { canvas[destination + channel] = bytes[start + channel] }
                        canvas[destination + 3] = UInt8(alpha)
                    } else {
                        // U26: retain straight samples between frames, truncate the
                        // straight over result, and premultiply only for readback.
                        let backgroundAlpha = Int(canvas[destination + 3]) * (255 - alpha)
                        let foregroundAlpha = alpha * 255
                        let totalAlpha = foregroundAlpha + backgroundAlpha
                        for channel in 0..<3 {
                            let color = Int(bytes[start + channel]) * foregroundAlpha
                                + Int(canvas[destination + channel]) * backgroundAlpha
                            canvas[destination + channel] = totalAlpha == 0 ? 0 : UInt8(color / totalAlpha)
                        }
                        canvas[destination + 3] = UInt8(totalAlpha / 255)
                    }
                }
            }
            if number == frameIndex { break }
            if let previous { canvas = previous }
            else if frame.disposal == 1 {
                for y in frame.y..<(frame.y + frame.height) {
                    let start = y*row + frame.x*4
                    canvas.resetBytes(in: start..<(start + frame.width*4))
                }
            }
        }
        for offset in stride(from: 0, to: canvas.count, by: 4) {
            let alpha = Int(canvas[offset + 3])
            for channel in 0..<3 {
                canvas[offset + channel] = UInt8((Int(canvas[offset + channel]) * alpha + 127) / 255)
            }
        }
        guard let provider = CGDataProvider(bytes: canvas), let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: row, space: space, bitmapInfo: CGBitmapInfo(rawValue: 1),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
