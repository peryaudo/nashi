// SPDX-License-Identifier: Apache-2.0
// D9: with the default policy.
import AVFAudio
import AVKit
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_route_selection_default_policy(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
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
    s.prepareRouteSelectionForPlayback { start, selection in
        log.add("start=\(start) selection=\(selection.rawValue)")
    }
    r.record("on_return", log.all.count)
    ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.5)
    r.record("completion", log.all)
    typealias R = AVAudioSession.RouteSelection
    r.record("raw", [R.none, .local, .external].map { $0.rawValue })
    r.record("undeclared", [-1, 7].map { (R(rawValue: $0).map { $0.rawValue }) as Any })
}
