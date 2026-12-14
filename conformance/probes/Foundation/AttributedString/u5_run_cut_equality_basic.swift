// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u5_run_cut_equality_basic(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    var parts = AttributedString("ab", attributes: attributes)
    parts.append(AttributedString("cd", attributes: attributes))
    let whole = AttributedString("ab" + "cd", attributes: attributes)
    r.record("equal", parts == whole)
}
