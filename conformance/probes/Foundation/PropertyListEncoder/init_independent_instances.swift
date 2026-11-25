// SPDX-License-Identifier: Apache-2.0
// Setting the format of one encoder leaves another new encoder as it was.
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

func probe_Foundation_PropertyListEncoder_init_independent_instances(_ r: Recorder) {
    let a = PropertyListEncoder()
    let b = PropertyListEncoder()
    let before = name(b.outputFormat)
    a.outputFormat = .openStep
    r.record("changed", name(a.outputFormat))
    r.record("otherBefore", before)
    r.record("otherAfter", name(b.outputFormat))
}
