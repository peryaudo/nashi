// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_object_conformances(_ r: Recorder) {
    func object<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol & SendableMetatype>(_: T.Type) {}
    object(AVAudioPlayer.self)
    object(AVAudioFormat.self)
    func shared<T: Sendable>(_: T.Type) {}
    shared(AVAudioFormat.self)
    func coding<T: NSCoding & NSSecureCoding>(_: T.Type) {}
    coding(AVAudioFormat.self)
    r.record("compiles", true)
}
