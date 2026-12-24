// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

private func use(_ player: AVAudioPlayer) {
    player.volume = 0.5
    _ = player.play()
    player.stop()
}

func probe_AVFAudio_AVAudioPlayer_compile_nonisolated_use(_ r: Recorder) {
    let _: (AVAudioPlayer) -> Void = use
    r.record("compiles", true)
}
