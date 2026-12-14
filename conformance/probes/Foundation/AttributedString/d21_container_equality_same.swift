// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d21_container_equality_same(_ r: Recorder) {
    let lhs = AttributeContainer.languageIdentifier("en")
    let rhs = AttributeContainer.languageIdentifier("en")
    r.record("equal", lhs == rhs)
}
