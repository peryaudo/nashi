// SPDX-License-Identifier: Apache-2.0
// An encoder is a reference: a change through a second name shows through the first.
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

func probe_Foundation_PropertyListEncoder_init_reference_semantics(_ r: Recorder) {
    let a = PropertyListEncoder()
    let b = a
    b.outputFormat = .openStep
    r.record("first", name(a.outputFormat))
    r.record("same", a === b)
}
