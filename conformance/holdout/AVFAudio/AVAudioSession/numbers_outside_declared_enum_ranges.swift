// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_numbers_outside_declared_enum_ranges(_ r: Recorder) {
    typealias S = AVAudioSession
    var out: [String: Any] = [:]
    for n in [2, 5, 9] as [UInt] {
        out["type_\(n)"] = (S.InterruptionType(rawValue: n).map { Int($0.rawValue) }) as Any
        out["reason_\(n)"] = (S.RouteChangeReason(rawValue: n).map { Int($0.rawValue) }) as Any
        out["override_\(n)"] = (S.PortOverride(rawValue: n).map { Int($0.rawValue) }) as Any
        out["policy_\(n)"] = (S.RouteSharingPolicy(rawValue: n).map { Int($0.rawValue) }) as Any
        out["permission_\(n)"] = (S.RecordPermission(rawValue: n).map { Int($0.rawValue) }) as Any
    }
    for n in [1, -50, 560030580] {
        out["error_\(n)"] = (S.ErrorCode(rawValue: n).map { $0.rawValue }) as Any
        out["rendering_\(n)"] = (S.RenderingMode(rawValue: n).map { $0.rawValue }) as Any
    }
    r.record("values", out)
}
