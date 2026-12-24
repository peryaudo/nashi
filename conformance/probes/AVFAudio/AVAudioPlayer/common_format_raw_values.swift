// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioPlayer_common_format_raw_values(_ r: Recorder) {
    let cases: [AVAudioCommonFormat] = [.otherFormat, .pcmFormatFloat32, .pcmFormatFloat64, .pcmFormatInt16, .pcmFormatInt32]
    r.record("raw", cases.map { $0.rawValue })
    for value: UInt in [5, 100, UInt.max] {
        r.record("outside_\(value)", AVAudioCommonFormat(rawValue: value) != nil)
    }
}
