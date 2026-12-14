// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d26_scoped_bridge_scope_type(_ r: Recorder) {
    let value = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("fr").replacementIndex(2))
    do {
        let object = try NSAttributedString(value, including: AttributeScopes.FoundationAttributes.self)
        let roundTrip = try AttributedString(object, including: AttributeScopes.FoundationAttributes.self)
        r.record("text", String(roundTrip.characters))
        r.record("language", roundTrip.languageIdentifier)
        r.record("replacement", roundTrip.replacementIndex)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
}
