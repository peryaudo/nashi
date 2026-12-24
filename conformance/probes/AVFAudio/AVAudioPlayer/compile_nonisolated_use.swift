// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_nonisolated_use(_ r: Recorder) {
    let _: (AVAudioPlayer) -> @Sendable () -> Void = { (player: AVAudioPlayer) -> @Sendable () -> Void in
        { player.volume = 0.5; _ = player.play(); player.stop() }
    }
    r.record("compiles", true)
}
