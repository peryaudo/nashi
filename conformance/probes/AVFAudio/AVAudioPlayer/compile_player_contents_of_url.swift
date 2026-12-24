// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_contents_of_url(_ r: Recorder) {
    let _: (URL) throws -> AVAudioPlayer = AVAudioPlayer.init(contentsOf:)
    let _: (URL, String?) throws -> AVAudioPlayer = AVAudioPlayer.init(contentsOf:fileTypeHint:)
    r.record("compiles", true)
}
