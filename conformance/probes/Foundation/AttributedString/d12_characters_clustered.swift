// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_characters_clustered(_ r: Recorder) {
    let value = AttributedString("e\u{301}👩‍🔬")
    r.record("characters", value.characters.map(String.init))
    r.record("reverse", value.characters.reversed().map(String.init))
}
