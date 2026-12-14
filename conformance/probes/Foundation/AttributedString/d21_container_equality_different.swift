// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d21_container_equality_different(_ r: Recorder) {
    let lhs = AttributeContainer.languageIdentifier("en")
    let rhs = AttributeContainer.languageIdentifier("ja")
    r.record("equal", lhs == rhs)
}
