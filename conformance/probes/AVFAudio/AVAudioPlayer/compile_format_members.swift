// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_format_members(_ r: Recorder) {
    let _: (AVAudioFormat) -> Double = { $0.sampleRate }
    let _: (AVAudioFormat) -> AVAudioChannelCount = { $0.channelCount }
    let _: (AVAudioFormat) -> AVAudioCommonFormat = { $0.commonFormat }
    let _: (AVAudioFormat) -> Bool = { $0.isInterleaved }
    let _: (AVAudioFormat) -> Bool = { $0.isStandard }
    let _: (AVAudioFormat) -> [String: Any] = { $0.settings }
    let _: (AVAudioFormat, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: (NSCoder) -> AVAudioFormat? = { AVAudioFormat(coder: $0) }
    let _: Bool = AVAudioFormat.supportsSecureCoding
    let _: UInt32.Type = AVAudioChannelCount.self
    r.record("compiles", true)
}
