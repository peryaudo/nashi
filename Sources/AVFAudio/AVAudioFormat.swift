// SPDX-License-Identifier: Apache-2.0

// What AVAudioPlayer.format and .settings answer with (docs/spec/AVFAudio/AVAudioPlayer.md).
import Foundation
internal import NashiRuntime

public typealias AVAudioChannelCount = UInt32

// An imported C enumeration: any raw value makes one.
@frozen public struct AVAudioCommonFormat: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let otherFormat = Self(rawValue: 0)!
    public static let pcmFormatFloat32 = Self(rawValue: 1)!
    public static let pcmFormatFloat64 = Self(rawValue: 2)!
    public static let pcmFormatInt16 = Self(rawValue: 3)!
    public static let pcmFormatInt32 = Self(rawValue: 4)!

    public init?(rawValue: UInt) { self.rawValue = rawValue }
    public let rawValue: UInt
}

@objc(AVAudioFormat)
open class AVAudioFormat: NSObject, NSSecureCoding, @unchecked Sendable {
    private let layout: AudioLayout

    init(layout: AudioLayout) {
        self.layout = layout
        super.init()
    }

    public required init?(coder: NSCoder) {
        let rate = coder.decodeDouble(forKey: "sampleRate")
        let channels = coder.decodeInteger(forKey: "channels")
        guard rate > 0, rate.isFinite, channels > 0, channels <= UInt32.max,
              let encoding = AudioLayout.Encoding(rawValue: coder.decodeInteger(forKey: "encoding")) else { return nil }
        layout = AudioLayout(sampleRate: rate, channels: channels, encoding: encoding,
                             bits: coder.decodeInteger(forKey: "bits"))
        super.init()
    }
    open func encode(with coder: NSCoder) {
        coder.encode(layout.sampleRate, forKey: "sampleRate")
        coder.encode(layout.channels, forKey: "channels")
        coder.encode(layout.encoding.rawValue, forKey: "encoding")
        coder.encode(layout.bits, forKey: "bits")
    }
    public class var supportsSecureCoding: Bool {
        // docs/spec/AVFAudio/AVAudioPlayer.md, "Format and settings".
        true
    }

    open override func isEqual(_ object: Any?) -> Bool {
        (object as? AVAudioFormat)?.layout == layout
    }
    open override var hash: Int {
        layout.hashValue
    }

    open var sampleRate: Double {
        layout.sampleRate
    }
    open var channelCount: AVAudioChannelCount {
        AVAudioChannelCount(layout.channels)
    }
    open var commonFormat: AVAudioCommonFormat {
        switch (layout.encoding, layout.bits) {
        case (.integer, 16): .pcmFormatInt16
        case (.integer, 32): .pcmFormatInt32
        case (.float, _): .pcmFormatFloat32
        default: .otherFormat
        }
    }
    open var isInterleaved: Bool {
        // docs/spec/AVFAudio/AVAudioPlayer.md, "Format and settings".
        true
    }
    open var isStandard: Bool {
        // docs/spec/AVFAudio/AVAudioPlayer.md, "Format and settings".
        false
    }
    open var settings: [String: Any] {
        var settings: [String: Any] = [AVSampleRateKey: layout.sampleRate, AVNumberOfChannelsKey: layout.channels]
        if layout.encoding == .mp3 {
            settings[AVFormatIDKey] = 0x2E6D_7033   // '.mp3'
            return settings
        }
        if layout.encoding == .float && layout.bits == 64 {
            nashiUnimplemented("AVAudioFormat.settings of 64-bit float samples")
        }
        settings[AVFormatIDKey] = 0x6C70_636D   // 'lpcm'
        settings[AVLinearPCMBitDepthKey] = layout.bits
        settings[AVLinearPCMIsBigEndianKey] = 0
        settings[AVLinearPCMIsFloatKey] = layout.encoding == .float ? 1 : 0
        settings[AVLinearPCMIsNonInterleaved] = 0
        return settings
    }
}
