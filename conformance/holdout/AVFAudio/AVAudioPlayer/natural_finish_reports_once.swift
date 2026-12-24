// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

private func tagMP3() -> Data {
    Data(base64Encoded: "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")!
}

private final class Log: NSObject, AVAudioPlayerDelegate {
    var flags: [Bool] = []
    var errors = 0
    var onMain: [Bool] = []
    var states: [[String: Any]] = []

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        flags.append(flag)
        onMain.append(Thread.isMainThread)
        states.append(["playing": player.isPlaying, "atZero": player.currentTime == 0,
                       "atLength": abs(player.currentTime - player.duration) < 0.000001])
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {
        errors += 1
    }
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_natural_finish_reports_once(_ r: Recorder) {
    let log = Log()
    let player = try! AVAudioPlayer(data: tagMP3())
    player.delegate = log
    player.play()
    ProbeRunLoop.run(until: { !log.flags.isEmpty }, timeout: 0.85)
    r.record("flags", log.flags)
    r.record("onMain", log.onMain)
    r.record("states", log.states)
}
