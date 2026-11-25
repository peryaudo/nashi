// SPDX-License-Identifier: Apache-2.0
// A second reference to an encoder changes the same object, with another format.
import Foundation
import ProbeKit

private func name(_ format: PropertyListSerialization.PropertyListFormat) -> String {
    switch format {
    case .xml: return "xml"
    case .binary: return "binary"
    case .openStep: return "openStep"
    @unknown default: return "unknown"
    }
}

func probe_Foundation_PropertyListEncoder_init_reference_semantics_other_format(_ r: Recorder) {
    let a = PropertyListEncoder()
    let b = a
    b.outputFormat = .binary
    r.record("first", name(a.outputFormat))
    r.record("same", a === b)
}
