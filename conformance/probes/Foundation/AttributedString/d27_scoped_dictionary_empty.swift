// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d27_scoped_dictionary_empty(_ r: Recorder) {
    let source: [NSAttributedString.Key: Any] = [:]
    do {
        let container = try AttributeContainer(source, including: \.foundation)
        let object = try Dictionary(container, including: \.foundation)
        r.record("keys", object.keys.map { $0.rawValue }.sorted())
        r.record("language", container.languageIdentifier)
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
}
