// SPDX-License-Identifier: Apache-2.0
// U16.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_interruption_and_media_absent(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    func attempt(_ body: () throws -> Void) -> [String: Any] {
        do {
            try body()
            return ["ok": true]
        } catch {
            let e = error as NSError
            return ["ok": false, "domain": e.domain, "code": e.code, "userInfoKeys": e.userInfo.keys.sorted()]
        }
    }
    final class Log: @unchecked Sendable {
        private let lock = NSLock()
        private var lines: [String] = []
        func add(_ line: String) {
            lock.lock()
            defer { lock.unlock() }
            lines.append(line)
        }
        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return lines
        }
    }
    let log = Log()
    let names = [("interruption", AVAudioSession.interruptionNotification),
                 ("lost", AVAudioSession.mediaServicesWereLostNotification),
                 ("reset", AVAudioSession.mediaServicesWereResetNotification),
                 ("hint", AVAudioSession.silenceSecondaryAudioHintNotification),
                 ("inputs", AVAudioSession.availableInputsChangeNotification),
                 ("mute", AVAudioSession.outputMuteStateChangeNotification)]
    let tokens = names.map { entry in
        let key = entry.0
        return NotificationCenter.default.addObserver(forName: entry.1, object: nil, queue: nil) { _ in log.add(key) }
    }
    defer { tokens.forEach { NotificationCenter.default.removeObserver($0) } }
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    r.record("mute_on", attempt { try s.setOutputMuted(true) })
    r.record("mute_off", attempt { try s.setOutputMuted(false) })
    r.record("deactivate", attempt { try s.setActive(false, options: .notifyOthersOnDeactivation) })
    ProbeRunLoop.run(for: 0.3)
    r.record("received", log.all.sorted())
}
