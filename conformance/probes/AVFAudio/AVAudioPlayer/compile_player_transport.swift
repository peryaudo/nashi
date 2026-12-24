// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_transport(_ r: Recorder) {
    let _: (AVAudioPlayer) -> Bool = { $0.prepareToPlay() }
    let _: (AVAudioPlayer) -> Bool = { $0.play() }
    let _: (AVAudioPlayer, TimeInterval) -> Bool = { $0.play(atTime: $1) }
    let _: (AVAudioPlayer) -> Void = { $0.pause() }
    let _: (AVAudioPlayer) -> Void = { $0.stop() }
    let _: (AVAudioPlayer) -> Bool = { $0.isPlaying }
    r.record("compiles", true)
}
