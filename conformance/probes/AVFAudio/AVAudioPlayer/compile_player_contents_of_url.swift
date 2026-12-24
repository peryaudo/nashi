// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_contents_of_url(_ r: Recorder) {
    let _: (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOfURL: $0) }
    let _: (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOfURL: $0, fileTypeHint: nil) }
    r.record("compiles", true)
}
