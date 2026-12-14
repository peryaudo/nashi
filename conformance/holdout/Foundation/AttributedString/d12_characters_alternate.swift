// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_characters_alternate(_ r: Recorder) {
    let value = AttributedString("🇨🇦x")
    r.record("characters", value.characters.map(String.init))
    r.record("reverse", value.characters.reversed().map(String.init))
}
