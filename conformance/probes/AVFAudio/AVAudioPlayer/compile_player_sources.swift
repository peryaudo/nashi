// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_sources(_ r: Recorder) {
    let _: (AVAudioPlayer) -> URL? = { $0.url }
    let _: (AVAudioPlayer) -> Data? = { $0.data }
    let _: (AVAudioPlayer) -> AVAudioFormat = { $0.format }
    let _: (AVAudioPlayer) -> [String: Any] = { $0.settings }
    let _: (AVAudioPlayer) -> (any AVAudioPlayerDelegate)? = { $0.delegate }
    let _: (AVAudioPlayer, (any AVAudioPlayerDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiles", true)
}
