// SPDX-License-Identifier: Apache-2.0

// What AVAudioPlayer.format and .settings answer with (docs/spec/AVFAudio/AVAudioPlayer.md).
import Foundation
internal import NashiRuntime

public typealias AVAudioChannelCount = UInt32

// The raw values are not documented; the spec memo asks a probe for them.
public enum AVAudioCommonFormat: RawRepresentable, Sendable {
    case otherFormat
    case pcmFormatFloat32
    case pcmFormatFloat64
    case pcmFormatInt16
    case pcmFormatInt32

    public init?(rawValue: UInt) {
        nashiUnimplemented("AVAudioCommonFormat.init(rawValue:)")
    }
    public var rawValue: UInt {
        nashiUnimplemented("AVAudioCommonFormat.rawValue")
    }
}

@objc(AVAudioFormat)
open class AVAudioFormat: NSObject, NSSecureCoding, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("AVAudioFormat.init(coder:)")
    }
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("AVAudioFormat.encode(with:)")
    }
    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("AVAudioFormat.supportsSecureCoding")
    }

    open var sampleRate: Double {
        nashiUnimplemented("AVAudioFormat.sampleRate")
    }
    open var channelCount: AVAudioChannelCount {
        nashiUnimplemented("AVAudioFormat.channelCount")
    }
    open var commonFormat: AVAudioCommonFormat {
        nashiUnimplemented("AVAudioFormat.commonFormat")
    }
    open var isInterleaved: Bool {
        nashiUnimplemented("AVAudioFormat.isInterleaved")
    }
    open var isStandard: Bool {
        nashiUnimplemented("AVAudioFormat.isStandard")
    }
    open var settings: [String: Any] {
        nashiUnimplemented("AVAudioFormat.settings")
    }
}
