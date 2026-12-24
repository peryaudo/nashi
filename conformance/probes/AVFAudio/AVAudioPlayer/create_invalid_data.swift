// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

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
func probe_AVFAudio_AVAudioPlayer_create_invalid_data(_ r: Recorder) {
    r.record("empty", outcome { try AVAudioPlayer(data: Data()) })
    r.record("text", outcome { try AVAudioPlayer(data: Data(String(repeating: "not audio at all. ", count: 40).utf8)) })
    let text = Data(String(repeating: "not audio at all. ", count: 40).utf8)
    r.record("textHintedMP3", outcome { try AVAudioPlayer(data: text, fileTypeHint: "public.mp3") })
    withFile("words.mp3", text) { url in
        r.record("textNamedMP3", outcome { try AVAudioPlayer(contentsOf: url) })
    }
    withFile("words.wav", text) { url in
        r.record("textNamedWave", outcome { try AVAudioPlayer(contentsOf: url) })
    }
}
