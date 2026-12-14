// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u5_run_cut_equality_alternate(_ r: Recorder) {
    let attributes = AttributeContainer.languageIdentifier("en")
    var parts = AttributedString("ab", attributes: attributes)
    parts.append(AttributedString("🙂", attributes: attributes))
    let whole = AttributedString("ab" + "🙂", attributes: attributes)
    r.record("equal", parts == whole)
}
