// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_common_format(_ r: Recorder) {
    let cases: [AVAudioCommonFormat] = [.otherFormat, .pcmFormatFloat32, .pcmFormatFloat64, .pcmFormatInt16, .pcmFormatInt32]
    let _: (UInt) -> AVAudioCommonFormat? = { AVAudioCommonFormat(rawValue: $0) }
    let _: (AVAudioCommonFormat) -> UInt = { $0.rawValue }
    func require<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(AVAudioCommonFormat.self)
    r.record("compiles", cases.count)
}
