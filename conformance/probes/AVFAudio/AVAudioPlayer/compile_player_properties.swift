// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_properties(_ r: Recorder) {
    let _: (AVAudioPlayer) -> Void = { (player: AVAudioPlayer) in
        let volume: Float = player.volume
        player.volume = volume
        player.setVolume(volume, fadeDuration: 1.0)
        let pan: Float = player.pan
        player.pan = pan
        let enabled: Bool = player.enableRate
        player.enableRate = enabled
        let rate: Float = player.rate
        player.rate = rate
        let loops: Int = player.numberOfLoops
        player.numberOfLoops = loops
        let time: TimeInterval = player.currentTime
        player.currentTime = time
        let _: TimeInterval = player.duration
        let _: TimeInterval = player.deviceCurrentTime
        let _: Int = player.numberOfChannels
        let enabledMeters: Bool = player.isMeteringEnabled
        player.isMeteringEnabled = enabledMeters
        player.updateMeters()
        let _: Float = player.averagePower(forChannel: 0)
        let _: Float = player.peakPower(forChannel: 0)
    }
    r.record("compiles", true)
}
