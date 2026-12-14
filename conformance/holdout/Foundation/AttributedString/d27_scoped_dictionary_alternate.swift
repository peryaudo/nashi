// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d27_scoped_dictionary_alternate(_ r: Recorder) {
    let source: [NSAttributedString.Key: Any] = [
        .init("NSLanguage"): "it", .init("NashiProbeUnknown"): "drop",
    ]
    do {
        let container = try AttributeContainer(source, including: AttributeScopes.FoundationAttributes.self)
        let object = try Dictionary(container, including: AttributeScopes.FoundationAttributes.self)
        r.record("keys", object.keys.map { $0.rawValue }.sorted())
        r.record("language", container.languageIdentifier)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
}
