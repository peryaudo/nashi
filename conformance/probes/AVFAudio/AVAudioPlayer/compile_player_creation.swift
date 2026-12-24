// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_player_creation(_ r: Recorder) {
    let _: (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOf: $0) }
    let _: (URL) throws -> AVAudioPlayer = { try AVAudioPlayer(contentsOf: $0, fileTypeHint: nil) }
    let _: (Data) throws -> AVAudioPlayer = { try AVAudioPlayer(data: $0) }
    let _: (Data) throws -> AVAudioPlayer = { try AVAudioPlayer(data: $0, fileTypeHint: "public.mp3") }
    r.record("compiles", true)
}
