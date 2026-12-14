// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d1_empty_default(_ r: Recorder) {
    let value = AttributedString()
    r.record("characters", String(value.characters))
    r.record("atEnd", value.startIndex == value.endIndex)
}
