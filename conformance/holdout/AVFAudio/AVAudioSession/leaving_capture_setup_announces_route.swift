// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_leaving_capture_setup_announces_route(_ r: Recorder) {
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
    try? s.setCategory(.record)
    try? s.setActive(true)
    ProbeRunLoop.run(for: 0.15)
    let identity = ObjectIdentifier(s)
    let token = NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: nil) { note in
        let value = note.userInfo?[AVAudioSessionRouteChangeReasonKey]
        let reason = (value as? UInt) ?? (value as? NSNumber)?.uintValue
        let previous = note.userInfo?[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription
        let inputs = previous?.inputs.map { $0.portType.rawValue } ?? []
        let outputs = previous?.outputs.map { $0.portType.rawValue } ?? []
        let keys = (note.userInfo?.keys.map { "\($0)" } ?? []).sorted()
        let sender = note.object.map { ObjectIdentifier($0 as AnyObject) == identity }
        log.add("reason=\(reason.map { "\($0)" } ?? "none") previousIn=\(inputs) previousOut=\(outputs) keys=\(keys) senderIsSession=\(sender.map { "\($0)" } ?? "nil") main=\(Thread.isMainThread)")
    }
    defer { NotificationCenter.default.removeObserver(token) }
    r.record("to_ambient", attempt { try s.setCategory(.ambient) })
    r.record("on_return", log.all.count)
    ProbeRunLoop.run(for: 0.25)
    r.record("received", log.all)
    r.record("mode", attempt { try s.setCategory(.playback, mode: .moviePlayback) })
    ProbeRunLoop.run(for: 0.2)
    r.record("all", log.all)
}
