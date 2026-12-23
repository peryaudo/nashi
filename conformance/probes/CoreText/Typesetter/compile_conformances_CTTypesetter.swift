// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_conformances_CTTypesetter(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CTTypesetter.self)
    r.record("compiled", true)
}
