// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

private func bareMP3() -> Data {
    Data(base64Encoded: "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")!
}

private func outcome(_ make: () throws -> AVAudioPlayer) -> [String: Any] {
    do {
        let player = try make()
        return ["created": true, "duration": player.duration, "channels": player.numberOfChannels]
    } catch {
        let failure = error as NSError
        return ["created": false, "domain": failure.domain, "code": failure.code]
    }
}

private func withFile(_ name: String, _ data: Data, _ body: (URL) -> Void) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }
    let url = root.appendingPathComponent(name)
    try! data.write(to: url)
    body(url)
}

@MainActor
func probe_AVFAudio_AVAudioPlayer_create_mp3_cut_frame(_ r: Recorder) {
    let whole = bareMP3()
    r.record("half", outcome { try AVAudioPlayer(data: whole.prefix(whole.count / 2 + 7)) })
    r.record("tiny", outcome { try AVAudioPlayer(data: whole.prefix(20)) })
    let zeros = Data(count: 64) + whole
    let letters = Data("leading words ".utf8) + whole
    r.record("zerosFirst", outcome { try AVAudioPlayer(data: zeros) })
    r.record("zerosFirstHinted", outcome { try AVAudioPlayer(data: zeros, fileTypeHint: "public.mp3") })
    r.record("lettersFirst", outcome { try AVAudioPlayer(data: letters) })
    r.record("lettersFirstHinted", outcome { try AVAudioPlayer(data: letters, fileTypeHint: "public.mp3") })
    withFile("shifted.mp3", zeros) { url in
        r.record("zerosFirstNamed", outcome { try AVAudioPlayer(contentsOf: url) })
    }
}
