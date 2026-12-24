// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_combined_options_across_categories(_ r: Recorder) {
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
    // The bit of farFieldInput is left out: it comes from what ran earlier in the process (a_fresh_route follows it).
    func state() -> [String: Any] {
        ["category": s.category.rawValue, "mode": s.mode.rawValue,
         "options": Int(s.categoryOptions.rawValue & ~AVAudioSession.CategoryOptions.farFieldInput.rawValue), "policy": Int(s.routeSharingPolicy.rawValue)]
    }
    typealias O = AVAudioSession.CategoryOptions
    typealias C = AVAudioSession.Category
    let rows: [(String, C, O)] = [
        ("loud", .playAndRecord, [.defaultToSpeaker, .allowBluetoothHFP, .allowBluetoothA2DP]),
        ("quiet", .playback, [.duckOthers, .allowBluetoothA2DP, .allowAirPlay]),
        ("capture", .record, [.allowBluetoothHFP, .farFieldInput, .mixWithOthers]),
        ("routes", .multiRoute, [.interruptSpokenAudioAndMixWithOthers, .duckOthers]),
        ("background", .ambient, [.duckOthers, .defaultToSpeaker]),
        ("unknownBits", .playback, O(rawValue: 1 << 20))]
    for (name, category, options) in rows {
        try? s.setCategory(.soloAmbient, mode: .default, options: [])
        var row = attempt { try s.setCategory(category, mode: .default, options: options) }
        row["state"] = state()
        r.record(name, row)
    }
}
