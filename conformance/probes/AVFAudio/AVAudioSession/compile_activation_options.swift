// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_activation_options(_ r: Recorder) {
    let _: AVAudioSessionActivationOptions.Type = AVAudioSessionActivationOptions.self
    let _: (UInt) -> AVAudioSessionActivationOptions = AVAudioSessionActivationOptions.init(rawValue:)
    let _: KeyPath<AVAudioSessionActivationOptions, UInt> = \AVAudioSessionActivationOptions.rawValue
    let _: AVAudioSessionDeactivationOptions.Type = AVAudioSessionDeactivationOptions.self
    let _: (UInt) -> AVAudioSessionDeactivationOptions = AVAudioSessionDeactivationOptions.init(rawValue:)
    let _: KeyPath<AVAudioSessionDeactivationOptions, UInt> = \AVAudioSessionDeactivationOptions.rawValue
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(AVAudioSessionActivationOptions.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(AVAudioSessionActivationOptions.self)
    func requireExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    requireExpressibleByArrayLiteral(AVAudioSessionActivationOptions.self)
    func requireOptionSet<T: OptionSet>(_: T.Type) {}
    requireOptionSet(AVAudioSessionActivationOptions.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(AVAudioSessionActivationOptions.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(AVAudioSessionActivationOptions.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(AVAudioSessionActivationOptions.self)
    func requireSetAlgebra<T: SetAlgebra>(_: T.Type) {}
    requireSetAlgebra(AVAudioSessionActivationOptions.self)
    requireBitwiseCopyable(AVAudioSessionDeactivationOptions.self)
    requireEquatable(AVAudioSessionDeactivationOptions.self)
    requireExpressibleByArrayLiteral(AVAudioSessionDeactivationOptions.self)
    requireOptionSet(AVAudioSessionDeactivationOptions.self)
    requireRawRepresentable(AVAudioSessionDeactivationOptions.self)
    requireSendable(AVAudioSessionDeactivationOptions.self)
    requireSendableMetatype(AVAudioSessionDeactivationOptions.self)
    requireSetAlgebra(AVAudioSessionDeactivationOptions.self)
    r.record("compiles", true)
}
