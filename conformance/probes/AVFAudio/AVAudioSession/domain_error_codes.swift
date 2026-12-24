// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_error_codes(_ r: Recorder) {
    let codes: [String: AVAudioSession.ErrorCode] = [
        "none": AVAudioSession.ErrorCode.none, "badParam": .badParam, "cannotInterruptOthers": .cannotInterruptOthers,
        "cannotStartPlaying": .cannotStartPlaying, "cannotStartRecording": .cannotStartRecording,
        "expiredSession": .expiredSession, "incompatibleCategory": .incompatibleCategory,
        "insufficientPriority": .insufficientPriority, "isBusy": .isBusy, "mediaServicesFailed": .mediaServicesFailed,
        "missingEntitlement": .missingEntitlement, "resourceNotAvailable": .resourceNotAvailable,
        "sessionNotActive": .sessionNotActive, "siriIsRecording": .siriIsRecording, "unspecified": .unspecified]
    r.record("raw", codes.mapValues { $0.rawValue })
    r.record("round_trip", codes.mapValues { AVAudioSession.ErrorCode(rawValue: $0.rawValue) == $0 })
}
