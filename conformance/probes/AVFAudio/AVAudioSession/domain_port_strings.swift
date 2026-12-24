// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_port_strings(_ r: Recorder) {
    typealias P = AVAudioSession.Port
    let ports: [P] = [.airPlay, .AVB, .bluetoothA2DP, .bluetoothHFP, .bluetoothLE, .builtInMic, .builtInReceiver,
                      .builtInSpeaker, .carAudio, .continuityMicrophone, .displayPort, .fireWire, .HDMI, .headphones,
                      .headsetMic, .lineIn, .lineOut, .PCI, .thunderbolt, .usbAudio, .virtual]
    r.record("ports", ports.map { $0.rawValue })
    let orientations: [AVAudioSession.Orientation] = [.top, .bottom, .front, .back, .left, .right]
    r.record("orientations", orientations.map { $0.rawValue })
    r.record("locations", [AVAudioSession.Location.upper, .lower].map { $0.rawValue })
    let patterns: [AVAudioSession.PolarPattern] = [.omnidirectional, .cardioid, .subcardioid, .stereo]
    r.record("polar_patterns", patterns.map { $0.rawValue })
    r.record("custom", [P(rawValue: "x").rawValue, AVAudioSession.Orientation(rawValue: "y").rawValue,
                        AVAudioSession.Location(rawValue: "z").rawValue, AVAudioSession.PolarPattern(rawValue: "").rawValue])
}
