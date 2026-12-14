// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d3_literal_explicit(_ r: Recorder) {
    let value: AttributedString = AttributedString(stringLiteral: "é")
    r.record("characters", String(value.characters))
    r.record("emptyAttributes", value.runs.allSatisfy { $0.attributes == AttributeContainer() })
}
