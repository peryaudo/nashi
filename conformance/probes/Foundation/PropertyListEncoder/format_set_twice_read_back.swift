// SPDX-License-Identifier: Apache-2.0
// outputFormat gives back the format it was set to last.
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

func probe_Foundation_PropertyListEncoder_format_set_twice_read_back(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .xml
    let first = name(e.outputFormat)
    e.outputFormat = .binary
    let second = name(e.outputFormat)
    e.outputFormat = .xml
    r.record("first", first)
    r.record("second", second)
    r.record("third", name(e.outputFormat))
}
