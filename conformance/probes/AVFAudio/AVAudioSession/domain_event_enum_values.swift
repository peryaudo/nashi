// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_event_enum_values(_ r: Recorder) {
    typealias S = AVAudioSession
    let types: [S.InterruptionType] = [.began, .ended]
    r.record("interruption_type", types.map { Int($0.rawValue) })
    let reasons: [S.InterruptionReason] = [.default, .appWasSuspended, .builtInMicMuted, .routeDisconnected]
    r.record("interruption_reason", reasons.map { Int($0.rawValue) })
    let changes: [S.RouteChangeReason] = [.unknown, .newDeviceAvailable, .oldDeviceUnavailable, .categoryChange, .override,
                                          .wakeFromSleep, .noSuitableRouteForCategory, .routeConfigurationChange]
    r.record("route_change_reason", changes.map { Int($0.rawValue) })
    let hints: [S.SilenceSecondaryAudioHintType] = [.begin, .end]
    r.record("silence_hint", hints.map { Int($0.rawValue) })
}
