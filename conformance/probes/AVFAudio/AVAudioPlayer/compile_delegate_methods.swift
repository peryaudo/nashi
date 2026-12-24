// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

private final class Everything: NSObject, AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {}
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {}
    func audioPlayerBeginInterruption(_ player: AVAudioPlayer) {}
    func audioPlayerEndInterruption(_ player: AVAudioPlayer) {}
    func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int) {}
    func audioPlayerEndInterruption(_ player: AVAudioPlayer, withFlags flags: Int) {}
}

private final class Nothing: NSObject, AVAudioPlayerDelegate {}

@MainActor
func probe_AVFAudio_AVAudioPlayer_compile_delegate_methods(_ r: Recorder) {
    let delegates: [any AVAudioPlayerDelegate] = [Everything(), Nothing()]
    r.record("compiles", delegates.count)
}
