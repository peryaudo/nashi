// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_option_bits(_ r: Recorder) {
    typealias O = AVAudioSession.CategoryOptions
    let options: [String: O] = [
        "mixWithOthers": .mixWithOthers, "duckOthers": .duckOthers, "allowBluetooth": .allowBluetooth,
        "allowBluetoothHFP": .allowBluetoothHFP, "allowBluetoothA2DP": .allowBluetoothA2DP, "allowAirPlay": .allowAirPlay,
        "defaultToSpeaker": .defaultToSpeaker,
        "interruptSpokenAudioAndMixWithOthers": .interruptSpokenAudioAndMixWithOthers,
        "overrideMutedMicrophoneInterruption": .overrideMutedMicrophoneInterruption, "farFieldInput": .farFieldInput,
        "bluetoothHighQualityRecording": .bluetoothHighQualityRecording]
    r.record("category_options", options.mapValues { Int($0.rawValue) })
    r.record("should_resume", Int(AVAudioSession.InterruptionOptions.shouldResume.rawValue))
    r.record("notify_others", Int(AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation.rawValue))
    r.record("deprecated_flags", [AVAudioSessionInterruptionFlags_ShouldResume, AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation])
}
