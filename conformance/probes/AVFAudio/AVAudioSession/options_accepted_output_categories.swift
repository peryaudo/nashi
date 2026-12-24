// SPDX-License-Identifier: Apache-2.0
// D7, U5.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_options_accepted_output_categories(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    typealias O = AVAudioSession.CategoryOptions
    let options: [(String, O)] = [
        ("mix", .mixWithOthers), ("duck", .duckOthers), ("hfp", .allowBluetoothHFP), ("a2dp", .allowBluetoothA2DP),
        ("airPlay", .allowAirPlay), ("speaker", .defaultToSpeaker), ("spoken", .interruptSpokenAudioAndMixWithOthers),
        ("mutedMic", .overrideMutedMicrophoneInterruption), ("farField", .farFieldInput),
        ("farFieldHFP", [.farFieldInput, .allowBluetoothHFP]), ("highQuality", .bluetoothHighQualityRecording)]
    func matrix(_ category: AVAudioSession.Category) {
        var rows: [String: String] = [:]
        // The bit of farFieldInput is left out: it comes from what ran earlier in the process (a_fresh_route follows it).
        func readBack() -> UInt {
            s.categoryOptions.rawValue & ~AVAudioSession.CategoryOptions.farFieldInput.rawValue
        }
        for (name, option) in options {
            try? s.setCategory(.soloAmbient, mode: .default, options: [])
            do {
                try s.setCategory(category, options: option)
                rows[name] = "ok \(s.category.rawValue) \(readBack())"
            } catch {
                let e = error as NSError
                rows[name] = "error \(e.domain) \(e.code) kept \(s.category.rawValue) \(readBack())"
            }
        }
        r.record(category.rawValue, rows)
    }
    matrix(.ambient)
    matrix(.soloAmbient)
    matrix(.playback)
}
