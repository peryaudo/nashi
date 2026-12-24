// SPDX-License-Identifier: Apache-2.0
// U18.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_observation_initial_delivery(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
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
    let volumeLog = Log()
    let routeLog = Log()
    let volume = s.observe(\.outputVolume, options: [.initial, .new]) { _, change in
        volumeLog.add("volume \(change.newValue.map { String(Double($0)) } ?? "nil")")
    }
    let route = s.observe(\.currentRoute, options: [.initial, .new]) { _, change in
        routeLog.add("route \(change.newValue?.outputs.map { $0.portType.rawValue } ?? [])")
    }
    defer {
        volume.invalidate()
        route.invalidate()
    }
    r.record("volume", volumeLog.all)
    r.record("route", routeLog.all)
}
