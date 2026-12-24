// SPDX-License-Identifier: Apache-2.0
// U1.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_raw_values_undeclared(_ r: Recorder) {
    typealias S = AVAudioSession
    var out: [String: Any] = [:]
    for n in [0, 3, 1000] as [UInt] {
        out["interruptionType_\(n)"] = (S.InterruptionType(rawValue: n).map { Int($0.rawValue) }) as Any
        out["interruptionReason_\(n)"] = (S.InterruptionReason(rawValue: n).map { Int($0.rawValue) }) as Any
        out["routeChangeReason_\(n)"] = (S.RouteChangeReason(rawValue: n).map { Int($0.rawValue) }) as Any
        out["portOverride_\(n)"] = (S.PortOverride(rawValue: n).map { Int($0.rawValue) }) as Any
        out["ioType_\(n)"] = (S.IOType(rawValue: n).map { Int($0.rawValue) }) as Any
        out["promptStyle_\(n)"] = (S.PromptStyle(rawValue: n).map { Int($0.rawValue) }) as Any
        out["recordPermission_\(n)"] = (S.RecordPermission(rawValue: n).map { Int($0.rawValue) }) as Any
        out["sharingPolicy_\(n)"] = (S.RouteSharingPolicy(rawValue: n).map { Int($0.rawValue) }) as Any
        out["silenceHint_\(n)"] = (S.SilenceSecondaryAudioHintType(rawValue: n).map { Int($0.rawValue) }) as Any
    }
    for n in [-1, 7, 1000] {
        out["errorCode_\(n)"] = (S.ErrorCode(rawValue: n).map { $0.rawValue }) as Any
        out["renderingMode_\(n)"] = (S.RenderingMode(rawValue: n).map { $0.rawValue }) as Any
        out["routeSelection_\(n)"] = (S.RouteSelection(rawValue: n).map { $0.rawValue }) as Any
        out["stereoOrientation_\(n)"] = (S.StereoOrientation(rawValue: n).map { $0.rawValue }) as Any
        out["injectionMode_\(n)"] = (S.MicrophoneInjectionMode(rawValue: n).map { $0.rawValue }) as Any
    }
    r.record("values", out)
}
