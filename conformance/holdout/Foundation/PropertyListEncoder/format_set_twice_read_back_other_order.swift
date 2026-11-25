// SPDX-License-Identifier: Apache-2.0
// outputFormat read back after each of three assignments, starting from binary.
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

func probe_Foundation_PropertyListEncoder_format_set_twice_read_back_other_order(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .binary
    let first = name(e.outputFormat)
    e.outputFormat = .xml
    let second = name(e.outputFormat)
    e.outputFormat = .binary
    r.record("first", first)
    r.record("second", second)
    r.record("third", name(e.outputFormat))
}
