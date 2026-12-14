// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_characters_basic(_ r: Recorder) {
    let value = AttributedString("abé")
    r.record("characters", value.characters.map(String.init))
    r.record("reverse", value.characters.reversed().map(String.init))
}
