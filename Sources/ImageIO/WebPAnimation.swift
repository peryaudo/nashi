// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
internal import FoundationEssentials
internal import CNashiImageCodecs
internal import NashiRuntime

// libwebp's animation decoder composes the canvas as ImageSource memo U46
// and U49 record. It reads the file's bytes for as long as it lives.
final class WebPAnimation: ImageSourceAnimation {
    private let bytes: UnsafeMutableBufferPointer<UInt8>
    let count: Int
    private let declaresAlpha: Bool
    private let foreignProfile: Bool
    private var animated = false
    private var canvasSize = (width: 0, height: 0)
    private var loopCount = 0
    // Each frame's duration in seconds.
    private var delays: [Double] = []
    private var decoder: OpaquePointer?
    private var composed = 0
    private var canvas: Data?

    init(_ data: Data) {
        bytes = .allocate(capacity: data.count)
        _ = bytes.initialize(from: data)
        var input = WebPData(bytes: UnsafePointer(bytes.baseAddress), size: bytes.count)
        // Only a file whose every chunk is present has frames.
        guard let demuxer = WebPDemux(&input) else {
            count = 0
            declaresAlpha = false
            foreignProfile = false
            return
        }
        count = Int(WebPDemuxGetI(demuxer, WEBP_FF_FRAME_COUNT))
        let flags = WebPDemuxGetI(demuxer, WEBP_FF_FORMAT_FLAGS)
        declaresAlpha = flags & UInt32(ALPHA_FLAG.rawValue) != 0
        animated = flags & UInt32(ANIMATION_FLAG.rawValue) != 0
        canvasSize = (Int(WebPDemuxGetI(demuxer, WEBP_FF_CANVAS_WIDTH)),
                      Int(WebPDemuxGetI(demuxer, WEBP_FF_CANVAS_HEIGHT)))
        loopCount = Int(WebPDemuxGetI(demuxer, WEBP_FF_LOOP_COUNT))
        var frame = WebPIterator()
        if WebPDemuxGetFrame(demuxer, 1, &frame) != 0 {
            repeat { delays.append(Double(frame.duration) / 1000) } while WebPDemuxNextFrame(&frame) != 0
            WebPDemuxReleaseIterator(&frame)
        }
        var chunk = WebPChunkIterator()
        if WebPDemuxGetChunk(demuxer, "ICCP", 1, &chunk) != 0 {
            foreignProfile = chunk.num_chunks != 1 || nashi_icc_srgb(chunk.chunk.bytes, chunk.chunk.size) == 0
            WebPDemuxReleaseChunkIterator(&chunk)
        } else {
            foreignProfile = false
        }
        WebPDemuxDelete(demuxer)
    }

    // U62: a file without all its chunks has an empty canvas and no frames.
    var containerProperties: PropertyValues? {
        [
            kCGImagePropertyFileSize: bytes.count,
            kCGImagePropertyWebPDictionary: [
                kCGImagePropertyWebPCanvasPixelWidth: canvasSize.width,
                kCGImagePropertyWebPCanvasPixelHeight: canvasSize.height,
                kCGImagePropertyWebPLoopCount: loopCount,
                kCGImagePropertyWebPFrameInfoArray: delays.map { frameTiming($0) },
            ] as PropertyValues,
        ]
    }

    func properties(at index: Int) -> PropertyValues {
        guard delays.indices.contains(index) else { return [:] }
        var properties: PropertyValues = [
            kCGImagePropertyPixelWidth: canvasSize.width,
            kCGImagePropertyPixelHeight: canvasSize.height,
            kCGImagePropertyDepth: 8,
            kCGImagePropertyColorModel: kCGImagePropertyColorModelRGB,
        ]
        if declaresAlpha { properties[kCGImagePropertyHasAlpha] = true }
        if animated { properties[kCGImagePropertyWebPDictionary] = frameTiming(delays[index]) }
        return properties
    }

    deinit {
        if let decoder { WebPAnimDecoderDelete(decoder) }
        bytes.deallocate()
    }

    func image(at index: Int) -> CGImage? {
        guard index >= 0 && index < count else { return nil }
        // Samples are not converted, so only sRGB ones can be tagged.
        if foreignProfile { nashiUnimplemented("CGImageSourceCreateImageAtIndex") }
        if decoder == nil {
            var options = WebPAnimDecoderOptions()
            guard WebPAnimDecoderOptionsInit(&options) != 0 else { return nil }
            options.color_mode = MODE_RGBA
            var input = WebPData(bytes: UnsafePointer(bytes.baseAddress), size: bytes.count)
            decoder = WebPAnimDecoderNew(&input, &options)
            composed = 0
        } else if index < composed - 1 {
            WebPAnimDecoderReset(decoder)
            composed = 0
        }
        var information = WebPAnimInfo()
        guard let decoder, WebPAnimDecoderGetInfo(decoder, &information) != 0 else { return nil }
        let width = Int(information.canvas_width), height = Int(information.canvas_height)
        while composed <= index {
            var buffer: UnsafeMutablePointer<UInt8>?
            var timestamp: Int32 = 0
            guard WebPAnimDecoderGetNext(decoder, &buffer, &timestamp) != 0, let buffer else {
                WebPAnimDecoderDelete(decoder)
                self.decoder = nil
                return nil
            }
            composed += 1
            if composed > index { canvas = Data(bytes: buffer, count: width * height * 4) }
        }
        guard let canvas else { return nil }
        let opaque = !declaresAlpha && stride(from: 3, to: canvas.count, by: 4).allSatisfy { canvas[$0] == 255 }
        return sourceCanvasImage(canvas, width: width, height: height, opaque: opaque)
    }
}
