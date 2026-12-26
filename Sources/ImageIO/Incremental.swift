// SPDX-License-Identifier: Apache-2.0
// The images of data that is not final yet (ImageSource memo U58 and U63).
import CoreGraphics
internal import CNashiImageCodecs
internal import FoundationEssentials
internal import Synchronization

/// A source's bytes, which its partial images read again after each update, on any thread.
final class ImageSourceData: Sendable {
    private let storage: Mutex<Data>
    init(_ bytes: Data) { storage = Mutex(bytes) }
    var bytes: Data {
        get { storage.withLock { $0 } }
        set { storage.withLock { $0 = newValue } }
    }
}

/// Whether the data states an 8-bit RGB PNG without a transparency chunk.
func isOpaqueRGBPNG(_ data: Data) -> Bool {
    let header = [UInt8](data.prefix(26))
    guard header.count == 26, header[24] == 8, header[25] == 2 else { return false }
    return !PNGChunk.all([UInt8](data)).contains { $0.kind == "tRNS" }
}

/// The pixels of one partial image, decoded from the source's current data.
private final class PartialImage: Sendable {
    private struct Decoded {
        var count: Int
        var pixels: Data
    }
    private let source: ImageSourceData
    private let type: CFString
    private let width: Int
    private let height: Int
    private let decoded: Mutex<Decoded>

    init(source: ImageSourceData, type: CFString, width: Int, height: Int, count: Int, pixels: Data) {
        self.source = source
        self.type = type
        self.width = width
        self.height = height
        decoded = Mutex(Decoded(count: count, pixels: pixels))
    }

    /// Data of another size or format leaves the last pixels.
    func current() -> Data {
        decoded.withLock { decoded in
            let bytes = source.bytes
            if bytes.count != decoded.count {
                decoded.count = bytes.count
                if let new = partialPixels(bytes, type: type), new.width == width, new.height == height {
                    decoded.pixels = new.pixels
                }
            }
            return decoded.pixels
        }
    }
}

/// The size of an RGB JPEG, the rows its data holds, and whether it ends where its first scan begins.
private func receivedJPEG(_ data: Data) -> (width: Int, height: Int, rows: Int, emptyScan: Bool)? {
    var width = 0, height = 0, rows = 0, emptyScan: Int32 = 0
    let success = data.withUnsafeBytes {
        nashi_jpeg_received($0.bindMemory(to: UInt8.self).baseAddress, $0.count, &width, &height, &rows, &emptyScan)
    }
    return success != 0 ? (width, height, rows, emptyScan != 0) : nil
}

// U65: a whole file's JPEG with no scan data has an image whose provider gives nothing.
func scanlessJPEGImage(_ data: Data) -> CGImage? {
    guard let (width, height, _, emptyScan) = receivedJPEG(data), emptyScan,
          let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    var callbacks = CGDataProviderDirectCallbacks(
        version: 0, getBytePointer: { _ in nil }, releaseBytePointer: nil,
        getBytesAtPosition: nil, releaseInfo: nil)
    guard let provider = CGDataProvider(directInfo: nil, size: off_t(width * height * 4), callbacks: &callbacks) else {
        return nil
    }
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                   bytesPerRow: width * 4, space: space,
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider,
                   decode: nil, shouldInterpolate: true, intent: .defaultIntent)
}

/// Straight-alpha RGBA rows with transparent zero where nothing has arrived, or nil
/// for data that has no such layout or has not reached its image data.
private func partialPixels(_ data: Data, type: CFString) -> (width: Int, height: Int, pixels: Data)? {
    switch type {
    case "public.png" where isOpaqueRGBPNG(data):
        var decoded = NashiSourcePixels()
        defer { nashi_source_free(decoded.icc) }
        let success = data.withUnsafeBytes {
            nashi_source_png($0.bindMemory(to: UInt8.self).baseAddress, $0.count, &decoded, 0, 1, 1)
        }
        guard success != 0, let pixels = decoded.pixels else { return nil }
        defer { nashi_source_free(pixels) }
        return (Int(decoded.width), Int(decoded.height),
                Data(bytes: pixels, count: Int(decoded.stride) * Int(decoded.height)))
    case "public.jpeg":
        guard let (width, height, rows, _) = receivedJPEG(data), let canvas = emptySourceCanvas(width: width, height: height) else { return nil }
        var pixels = canvas
        if rows > 0, let image = decodeSourceImage(data, type: type, allowTruncatedJPEG: true),
           image.width == width, image.bitsPerPixel == 32, let bytes = image.dataProvider?.nashiBytes {
            let count = min(rows, height) * width * 4
            pixels.replaceSubrange(0..<count, with: bytes.prefix(count))
        }
        return (width, height, pixels)
    default:
        return nil
    }
}

func partialSourceImage(_ source: ImageSourceData, type: CFString?) -> CGImage? {
    let bytes = source.bytes
    guard let type, let first = partialPixels(bytes, type: type),
          let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    let partial = PartialImage(source: source, type: type, width: first.width, height: first.height,
                               count: bytes.count, pixels: first.pixels)
    var callbacks = CGDataProviderDirectCallbacks(
        version: 0, getBytePointer: nil, releaseBytePointer: nil,
        getBytesAtPosition: { info, buffer, position, count in
            let pixels = Unmanaged<PartialImage>.fromOpaque(info!).takeUnretainedValue().current()
            let start = min(Int(position), pixels.count)
            let copied = min(count, pixels.count - start)
            pixels.withUnsafeBytes { bytes in
                buffer.copyMemory(from: bytes.baseAddress! + start, byteCount: copied)
            }
            return copied
        },
        releaseInfo: { info in Unmanaged<PartialImage>.fromOpaque(info!).release() })
    let info = Unmanaged.passRetained(partial).toOpaque()
    guard let provider = CGDataProvider(directInfo: info, size: off_t(first.pixels.count), callbacks: &callbacks) else {
        Unmanaged<PartialImage>.fromOpaque(info).release()
        return nil
    }
    return CGImage(width: first.width, height: first.height, bitsPerComponent: 8, bitsPerPixel: 32,
                   bytesPerRow: first.width * 4, space: space,
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), provider: provider,
                   decode: nil, shouldInterpolate: true, intent: .defaultIntent)
}
