// SPDX-License-Identifier: Apache-2.0
// The raw values of the route selection results.
import AVFAudio
import AVKit
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_route_selection(_ r: Recorder) {
    typealias R = AVAudioSession.RouteSelection
    r.record("raw", [R.none, .local, .external].map { $0.rawValue })
    r.record("undeclared", [-1, 7].map { (R(rawValue: $0).map { $0.rawValue }) as Any })
}
