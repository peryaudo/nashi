// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

func probe_AVFAudio_AVAudioPlayer_compile_object_conformances(_ r: Recorder) {
    func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol & Sendable & SendableMetatype>(_: T.Type) {}
    require(AVAudioPlayer.self)
    require(AVAudioFormat.self)
    func coding<T: NSCoding & NSSecureCoding>(_: T.Type) {}
    coding(AVAudioFormat.self)
    r.record("compiles", true)
}
