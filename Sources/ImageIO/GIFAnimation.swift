// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
internal import FoundationEssentials
internal import CNashiImageCodecs
internal import NashiRuntime

// giflib reads the records; the canvas, disposal and transparency follow
// ImageSource memo U46–U48.
final class GIFAnimation: ImageSourceAnimation {
    private final class Input {
        let bytes: [UInt8]
        var offset = 0
        init(_ bytes: [UInt8]) { self.bytes = bytes }
    }

    // One pass over the file, positioned between its records.
    private final class Reader {
        let input: Input
        let file: UnsafeMutablePointer<GifFileType>
        // Whether an ICC profile extension read so far is other than sRGB.
        private(set) var foreignProfile = false
        // The times the frames play, and whether the trailer was reached.
        private(set) var loopCount = 1
        private(set) var ended = false
        private(set) var hasControl = false

        init?(_ bytes: [UInt8]) {
            input = Input(bytes)
            var error: Int32 = 0
            let read: InputFunc = { file, destination, count in
                let input = Unmanaged<Input>.fromOpaque(file!.pointee.UserData).takeUnretainedValue()
                let copied = min(Int(count), input.bytes.count - input.offset)
                input.bytes.withUnsafeBufferPointer { bytes in
                    destination!.update(from: bytes.baseAddress! + input.offset, count: copied)
                }
                input.offset += copied
                return Int32(copied)
            }
            guard let file = DGifOpen(Unmanaged.passUnretained(input).toOpaque(), read, &error) else { return nil }
            self.file = file
        }

        deinit { _ = DGifCloseFile(file, nil) }

        // Advances to the next image's data and returns its graphic control,
        // or nil at the end of the readable records.
        func nextImage() -> GraphicsControlBlock? {
            var control = GraphicsControlBlock(DisposalMode: 0, UserInputFlag: false,
                                               DelayTime: 0, TransparentColor: -1)
            hasControl = false
            while true {
                var type = UNDEFINED_RECORD_TYPE
                guard DGifGetRecordType(file, &type) == GIF_OK else { return nil }
                switch type {
                case IMAGE_DESC_RECORD_TYPE:
                    return DGifGetImageDesc(file) == GIF_OK ? control : nil
                case EXTENSION_RECORD_TYPE:
                    var code: Int32 = 0
                    var block: UnsafeMutablePointer<GifByteType>?
                    guard DGifGetExtension(file, &code, &block) == GIF_OK else { return nil }
                    // The ICC application extension: its name, then the
                    // profile in the following blocks.
                    let holdsProfile = code == APPLICATION_EXT_FUNC_CODE && block.map {
                        $0[0] == 11 && "ICCRGBG1012".utf8.elementsEqual(UnsafeBufferPointer(start: $0 + 1, count: 11))
                    } == true
                    let holdsLoop = code == APPLICATION_EXT_FUNC_CODE && block.map {
                        $0[0] == 11 && "NETSCAPE2.0".utf8.elementsEqual(UnsafeBufferPointer(start: $0 + 1, count: 11))
                    } == true
                    var profile: [UInt8] = []
                    while let bytes = block {
                        if code == GRAPHICS_EXT_FUNC_CODE {
                            if DGifExtensionToGCB(Int(bytes[0]), bytes + 1, &control) == GIF_OK { hasControl = true }
                        }
                        guard DGifGetExtensionNext(file, &block) == GIF_OK else { return nil }
                        // U60: a repeat count of n plays n + 1 times, and 0 stays 0.
                        if holdsLoop, let next = block, next[0] == 3, next[1] == 1 {
                            let repeats = Int(next[2]) | Int(next[3]) << 8
                            loopCount = repeats == 0 ? 0 : repeats + 1
                        }
                        if holdsProfile, let next = block {
                            profile += UnsafeBufferPointer(start: next + 1, count: Int(next[0]))
                        }
                    }
                    if holdsProfile && nashi_icc_srgb(profile, profile.count) == 0 { foreignProfile = true }
                default:
                    ended = type == TERMINATE_RECORD_TYPE
                    return nil
                }
            }
        }

        // False if the image's data ends before its terminator.
        func skipImage() -> Bool {
            var size: Int32 = 0
            var block: UnsafeMutablePointer<GifByteType>?
            guard DGifGetCode(file, &size, &block) == GIF_OK else { return false }
            while block != nil {
                guard DGifGetCodeNext(file, &block) == GIF_OK else { return false }
            }
            return true
        }
    }

    private let bytes: [UInt8]
    let count: Int
    private let foreignProfile: Bool
    // Each whole frame's delay in seconds, or nil without a graphic control.
    private var delays: [Double?] = []
    private var screen: (width: Int, height: Int, globalColors: Bool)?
    private var loopCount = 1
    private var ended = false
    private var reader: Reader?
    private var canvas: Data?
    private var composed = 0
    // The canvas the next image is drawn on, after the last one's disposal.
    private var disposed: Data?

    init(_ data: Data) {
        bytes = [UInt8](data)
        var foreignProfile = false
        var delays: [Double?] = []
        if let reader = Reader(bytes) {
            while let control = reader.nextImage(), reader.skipImage() {
                delays.append(reader.hasControl ? Double(control.DelayTime) / 100 : nil)
            }
            foreignProfile = reader.foreignProfile
            screen = (Int(reader.file.pointee.SWidth), Int(reader.file.pointee.SHeight),
                      reader.file.pointee.SColorMap != nil)
            loopCount = reader.loopCount
            ended = reader.ended
        }
        self.foreignProfile = foreignProfile
        self.delays = delays
        count = delays.count
    }

    var containerProperties: PropertyValues? {
        var properties: PropertyValues = [kCGImagePropertyFileSize: bytes.count]
        // U61: the size alone before the file opens, nothing while it lacks its end.
        guard let screen else { return properties }
        guard ended else { return nil }
        properties[kCGImagePropertyGIFDictionary] = [
            kCGImagePropertyGIFCanvasPixelWidth: screen.width,
            kCGImagePropertyGIFCanvasPixelHeight: screen.height,
            kCGImagePropertyGIFHasGlobalColorMap: screen.globalColors,
            kCGImagePropertyGIFLoopCount: loopCount,
            kCGImagePropertyGIFFrameInfoArray: delays.map { frameTiming($0 ?? 0) },
        ] as PropertyValues
        return properties
    }

    func properties(at index: Int) -> PropertyValues {
        guard let screen, delays.indices.contains(index) else { return [:] }
        var properties: PropertyValues = [
            kCGImagePropertyPixelWidth: screen.width,
            kCGImagePropertyPixelHeight: screen.height,
            kCGImagePropertyDepth: 8,
            kCGImagePropertyColorModel: kCGImagePropertyColorModelRGB,
        ]
        if !foreignProfile { properties[kCGImagePropertyProfileName] = "sRGB IEC61966-2.1" }
        // As the image's alpha (U47).
        if index > 0 || !isOpaque(composedThrough(index)) { properties[kCGImagePropertyHasAlpha] = true }
        if let delay = delays[index] { properties[kCGImagePropertyGIFDictionary] = frameTiming(delay) }
        return properties
    }

    private func composedThrough(_ index: Int) -> Data? {
        if index < composed - 1 || reader == nil { restart() }
        while composed <= index {
            guard compose() else {
                reader = nil
                return nil
            }
        }
        return canvas
    }

    private func isOpaque(_ canvas: Data?) -> Bool {
        guard let canvas else { return false }
        return stride(from: 3, to: canvas.count, by: 4).allSatisfy { canvas[$0] == 255 }
    }

    func image(at index: Int) -> CGImage? {
        guard index >= 0 && index < count else { return nil }
        // Samples are not converted, so only sRGB ones can be tagged.
        if foreignProfile { nashiUnimplemented("CGImageSourceCreateImageAtIndex") }
        guard let canvas = composedThrough(index), let reader else { return nil }
        let opaque = index == 0 && isOpaque(canvas)
        return sourceCanvasImage(canvas, width: Int(reader.file.pointee.SWidth),
                                 height: Int(reader.file.pointee.SHeight), opaque: opaque)
    }

    private func restart() {
        reader = Reader(bytes)
        composed = 0
        canvas = nil
        disposed = nil
    }

    private func compose() -> Bool {
        guard let reader, let control = reader.nextImage() else { return false }
        let screenWidth = Int(reader.file.pointee.SWidth)
        let screenHeight = Int(reader.file.pointee.SHeight)
        let frame = reader.file.pointee.Image
        let left = Int(frame.Left), top = Int(frame.Top)
        let width = Int(frame.Width), height = Int(frame.Height)
        guard left >= 0, top >= 0, width > 0, height > 0,
              let map = frame.ColorMap ?? reader.file.pointee.SColorMap,
              var pixels = disposed ?? emptySourceCanvas(width: screenWidth, height: screenHeight)
        else { return false }
        let previous = control.DisposalMode == DISPOSE_PREVIOUS ? pixels : nil
        let colors = map.pointee.Colors!
        let colorCount = Int(map.pointee.ColorCount)
        var line = [GifPixelType](repeating: 0, count: width)
        // Interlaced images store every eighth row first, then the gaps.
        let passes = frame.Interlace ? [(0, 8), (4, 8), (2, 4), (1, 2)] : [(0, 1)]
        for (first, step) in passes {
            for y in stride(from: first, to: height, by: step) {
                guard line.withUnsafeMutableBufferPointer({
                    DGifGetLine(reader.file, $0.baseAddress, Int32(width))
                }) == GIF_OK else { return false }
                guard top + y < screenHeight else { continue }
                for x in 0..<max(0, min(width, screenWidth - left)) {
                    let color = Int(line[x])
                    if color == Int(control.TransparentColor) { continue }
                    guard color < colorCount else { return false }
                    let destination = ((top + y) * screenWidth + left + x) * 4
                    pixels[destination] = colors[color].Red
                    pixels[destination + 1] = colors[color].Green
                    pixels[destination + 2] = colors[color].Blue
                    pixels[destination + 3] = 255
                }
            }
        }
        canvas = pixels
        composed += 1
        if let previous {
            pixels = previous
        } else if control.DisposalMode == DISPOSE_BACKGROUND && left < screenWidth {
            let length = min(width, screenWidth - left) * 4
            for y in top..<max(top, min(screenHeight, top + height)) {
                let start = (y * screenWidth + left) * 4
                pixels.resetBytes(in: start..<(start + length))
            }
        }
        disposed = pixels
        return true
    }
}
