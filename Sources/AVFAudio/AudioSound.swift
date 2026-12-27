// SPDX-License-Identifier: Apache-2.0

// What a player is made from: the file type and layout read from the bytes, and the decoded samples
// (docs/spec/AVFAudio/AVAudioPlayer.md, "Creation").
import Foundation
internal import CNashiAudio
internal import NashiRuntime

/// The sample layout an `AVAudioFormat` describes.
struct AudioLayout: Hashable {
    /// `unknown` is what the format of a header cut short says: no format id.
    enum Encoding: Int { case integer, float, mp3, unknown }

    var sampleRate: Double
    var channels: Int
    var encoding: Encoding
    var bits: Int

    /// The layout of the samples a player hands out: floats of either width are 32-bit.
    var delivered: AudioLayout {
        var layout = self
        if encoding == .float { layout.bits = 32 }
        return layout
    }
}

/// The decoded samples: `frames` frames of `channels` interleaved floats.
final class AudioClip: @unchecked Sendable {
    let raw: NashiAudioClip

    init(_ raw: NashiAudioClip) { self.raw = raw }

    deinit {
        var copy = raw
        nashi_audio_clip_free(&copy)
    }
}

struct AudioSound {
    /// The four-character code of the container, as the settings name it.
    var fileType: Int
    /// No layout: a WAV cut inside its format chunk makes a player without one.
    var layout: AudioLayout?
    /// What such a player's `format` still reads from the bytes of the cut chunk.
    var cutHeader: AudioLayout?
    var clip: AudioClip?
    /// Infinite for samples at a rate of 0, which are never decoded.
    var duration: Double

    var frames: Int { clip.map { Int($0.raw.frames) } ?? 0 }

    static let waveType = 0x5741_5645   // 'WAVE'
    static let mp3Type = 0x4D50_4733    // 'MPG3'
    static let mp3Hint = "public.mp3"

    // The OSStatus values a failed creation throws.
    static let endOfFile = -39
    static let unspecified = 0x7768_743F        // 'wht?'
    static let unsupportedType = 0x7479_703F    // 'typ?'
    static let invalidFile = 0x6474_613F        // 'dta?'
    static let badFormat = 0x666D_743F          // 'fmt?'
    static let permission = -54

    static func failure(_ code: Int) -> NSError {
        NSError(domain: NSOSStatusErrorDomain, code: code)
    }

    /// The bytes of a local file; only a regular file, or a link to one, is read.
    static func contents(of url: URL) throws -> Data {
        guard url.isFileURL else { nashiUnimplemented("AVAudioPlayer.init(contentsOf:) with a URL that is no file URL") }
        let path = url.resolvingSymlinksInPath().path
        guard (try? FileManager.default.attributesOfItem(atPath: path))?[.type] as? FileAttributeType == .typeRegular else {
            throw failure(unspecified)
        }
        guard FileManager.default.isReadableFile(atPath: path) else { throw failure(permission) }
        guard let data = FileManager.default.contents(atPath: path) else { throw failure(unspecified) }
        return data
    }

    /// `pathExtension` is that of the file's URL; a file named `.mp3` is read as MP3 alone.
    init(data: Data, hint: String?, pathExtension: String) throws {
        let bytes = [UInt8](data)
        guard !bytes.isEmpty else { throw Self.failure(Self.endOfFile) }
        let namedMP3 = pathExtension.lowercased() == "mp3"
        if Self.matches(bytes, 0, "RIFF") && Self.matches(bytes, 8, "WAVE") {
            guard !namedMP3 else { throw Self.failure(Self.invalidFile) }
            self = try Self.wave(bytes)
            return
        }
        Self.refuseOtherFormats(bytes)
        guard Self.matches(bytes, 0, "ID3") || Self.startsMP3Frame(bytes) || namedMP3 || hint == Self.mp3Hint else {
            throw Self.failure(Self.unsupportedType)
        }
        guard let clip = Self.decode(bytes), clip.raw.frames > 0 else { throw Self.failure(Self.invalidFile) }
        fileType = Self.mp3Type
        layout = AudioLayout(sampleRate: Double(clip.raw.sample_rate), channels: Int(clip.raw.channels),
                             encoding: .mp3, bits: 0)
        duration = Double(clip.raw.frames) / Double(clip.raw.sample_rate)
        self.clip = clip
    }

    private init(layout: AudioLayout?, clip: AudioClip?, duration: Double, cutHeader: AudioLayout? = nil) {
        fileType = Self.waveType
        self.layout = layout
        self.cutHeader = cutHeader
        self.clip = clip
        self.duration = duration
    }

    private static func matches(_ bytes: [UInt8], _ offset: Int, _ text: String) -> Bool {
        bytes.dropFirst(offset).starts(with: text.utf8)
    }

    private static func startsMP3Frame(_ bytes: [UInt8]) -> Bool {
        bytes.count >= 3 && bytes[0] == 0xFF && bytes[1] & 0xE0 == 0xE0 && bytes[1] & 0x06 != 0
            && bytes[2] & 0xF0 != 0xF0 && bytes[2] & 0x0C != 0x0C
    }

    /// Traps on the audio formats Apple reads and Nashi does not (ADR-0313 (3)).
    private static func refuseOtherFormats(_ bytes: [UInt8]) {
        let containers = [(0, "FORM", "AIFF"), (0, "caff", "CAF"), (0, "fLaC", "FLAC"), (0, "OggS", "Ogg"),
                          (4, "ftyp", "MPEG-4"), (0, "RF64", "RF64"), (0, "RIFX", "RIFX"), (0, "#!AMR", "AMR")]
        for (offset, magic, name) in containers where matches(bytes, offset, magic) {
            if name == "MPEG-4" { requireAACDecoder() }
            nashiUnimplemented("AVAudioPlayer: \(name) audio")
        }
        if bytes.count >= 2 && bytes[0] == 0xFF && bytes[1] & 0xF6 == 0xF0 {
            requireAACDecoder()
            nashiUnimplemented("AVAudioPlayer: AAC audio")
        }
    }

    private static func requireAACDecoder() {
        guard nashi_audio_has_aac() != 0 else {
            nashiUnimplemented("AVAudioPlayer: AAC decoder (LGPL libavcodec, libavformat, libavutil and libswresample)")
        }
    }

    private static func decode(_ bytes: [UInt8]) -> AudioClip? {
        var raw = NashiAudioClip()
        guard nashi_audio_decode(bytes, bytes.count, &raw) == 0 else { return nil }
        return AudioClip(raw)
    }

    private static func wave(_ bytes: [UInt8]) throws -> AudioSound {
        func number(_ offset: Int, _ count: Int) -> Int {
            (0..<count).reduce(0) { $0 | Int(bytes[offset + $1]) << (8 * $1) }
        }
        var layout: AudioLayout?
        var dataLength: Int?
        var offset = 12
        while offset + 8 <= bytes.count {
            let size = number(offset + 4, 4)
            let body = offset + 8
            if matches(bytes, offset, "fmt ") {
                guard size >= 16 else { throw failure(invalidFile) }
                if body + 16 > bytes.count {
                    var header: AudioLayout?
                    if body + 8 <= bytes.count {
                        header = AudioLayout(sampleRate: Double(number(body + 4, 4)), channels: number(body + 2, 2),
                                             encoding: .unknown, bits: 0)
                    }
                    return AudioSound(layout: nil, clip: nil, duration: 0, cutHeader: header)
                }
                var tag = number(body, 2)
                if tag == 0xFFFE {
                    guard size >= 40, body + 26 <= bytes.count else { throw failure(invalidFile) }
                    tag = number(body + 24, 2)
                }
                let channels = number(body + 2, 2), rate = number(body + 4, 4), bits = number(body + 14, 2)
                guard tag == 1 || tag == 3 else { nashiUnimplemented("AVAudioPlayer: compressed WAV audio") }
                guard channels > 0 else { throw failure(badFormat) }
                guard tag == 1 ? [8, 16, 24, 32].contains(bits) : [32, 64].contains(bits) else {
                    nashiUnimplemented("AVAudioPlayer: WAV audio of \(bits)-bit samples")
                }
                layout = AudioLayout(sampleRate: Double(rate), channels: channels,
                                     encoding: tag == 1 ? .integer : .float, bits: bits)
            } else if matches(bytes, offset, "data") {
                dataLength = min(size, bytes.count - body)
                break
            }
            offset = body + size + size % 2
        }
        guard let layout else { throw failure(invalidFile) }
        let whole = (dataLength ?? 0) / (layout.channels * layout.bits / 8)
        if layout.sampleRate == 0 {
            guard whole > 0 else { nashiUnimplemented("AVAudioPlayer: WAV audio at a rate of 0 without samples") }
            return AudioSound(layout: layout, clip: nil, duration: .infinity)
        }
        if whole == 0 {
            return AudioSound(layout: layout, clip: nil, duration: 0)
        }
        guard let clip = decode(bytes), Int(clip.raw.channels) == layout.channels else { throw failure(invalidFile) }
        return AudioSound(layout: layout, clip: clip, duration: Double(clip.raw.frames) / layout.sampleRate)
    }
}
