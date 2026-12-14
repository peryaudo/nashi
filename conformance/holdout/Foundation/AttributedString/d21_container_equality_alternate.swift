// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d21_container_equality_alternate(_ r: Recorder) {
    let lhs = AttributeContainer.languageIdentifier("en")
    let rhs = AttributeContainer.languageIdentifier("en").replacementIndex(0)
    r.record("equal", lhs == rhs)
}
