// SPDX-License-Identifier: Apache-2.0
// D7, U5.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_option_outcome_with_input(_ r: Recorder) {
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
    func state() -> [String: Any] {
        ["category": s.category.rawValue, "mode": s.mode.rawValue,
         "options": Int(s.categoryOptions.rawValue), "policy": Int(s.routeSharingPolicy.rawValue)]
    }
    typealias O = AVAudioSession.CategoryOptions
    let options: [(String, O)] = [
        ("mix", .mixWithOthers), ("duck", .duckOthers), ("hfp", .allowBluetoothHFP), ("a2dp", .allowBluetoothA2DP),
        ("airPlay", .allowAirPlay), ("speaker", .defaultToSpeaker), ("spoken", .interruptSpokenAudioAndMixWithOthers),
        ("mutedMic", .overrideMutedMicrophoneInterruption), ("farField", .farFieldInput),
        ("farFieldHFP", [.farFieldInput, .allowBluetoothHFP]), ("highQuality", .bluetoothHighQualityRecording)]
    for category in [.record, .playAndRecord, .multiRoute] as [AVAudioSession.Category] {
        var rows: [String: String] = [:]
        func readBack() -> UInt {
            s.categoryOptions.rawValue & ~AVAudioSession.CategoryOptions.farFieldInput.rawValue
        }
        for (name, option) in options {
            try? s.setCategory(.soloAmbient, mode: .default, options: [])
            do {
                try s.setCategory(category, options: option)
                rows[name] = "ok \(readBack())"
            } catch {
                rows[name] = "error \((error as NSError).code) \(s.category.rawValue) \(readBack())"
            }
        }
        r.record(category.rawValue, rows)
    }
}
