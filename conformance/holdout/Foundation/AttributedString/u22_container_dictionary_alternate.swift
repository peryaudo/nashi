// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u22_container_dictionary_alternate(_ r: Recorder) {
    let source: [NSAttributedString.Key: Any] = [
        .init("NSLanguage"): "ja", .init("NashiProbeUnknown"): "discard",
    ]
    let container = AttributeContainer(source)
    let result = Dictionary(container)
    r.record("keys", result.keys.map { $0.rawValue }.sorted())
    r.record("link", container.link?.absoluteString)
    r.record("urlKeys", result.filter { $0.value is NSURL }.keys.map { $0.rawValue }.sorted())
    r.record(
        "nativeURLKeys", result.filter { type(of: $0.value) == URL.self }.keys.map { $0.rawValue }.sorted())
}
