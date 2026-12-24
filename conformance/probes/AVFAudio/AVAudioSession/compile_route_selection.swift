// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import AVKit
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_route_selection(_ r: Recorder) {
    let _: (Int) -> AVAudioSession.RouteSelection? = AVAudioSession.RouteSelection.init(rawValue:)
    let _: KeyPath<AVAudioSession.RouteSelection, Int> = \AVAudioSession.RouteSelection.rawValue
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.external
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.local
    let _: AVAudioSession.RouteSelection = AVAudioSession.RouteSelection.none
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    func requireEquatable<T: Equatable>(_: T.Type) {}
    func requireHashable<T: Hashable>(_: T.Type) {}
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    func requireSendable<T: Sendable>(_: T.Type) {}
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireBitwiseCopyable(AVAudioSession.RouteSelection.self)
    requireEquatable(AVAudioSession.RouteSelection.self)
    requireHashable(AVAudioSession.RouteSelection.self)
    requireRawRepresentable(AVAudioSession.RouteSelection.self)
    requireSendable(AVAudioSession.RouteSelection.self)
    requireSendableMetatype(AVAudioSession.RouteSelection.self)
    func methods(_ s: AVAudioSession) {
        s.prepareRouteSelectionForPlayback(completionHandler: { (_: Bool, _: AVAudioSession.RouteSelection) in })
    }
    func later(_ s: AVAudioSession) async {
        let _: (Bool, AVAudioSession.RouteSelection) = await s.prepareRouteSelectionForPlayback()
    }
    r.record("compiles", true)
}
