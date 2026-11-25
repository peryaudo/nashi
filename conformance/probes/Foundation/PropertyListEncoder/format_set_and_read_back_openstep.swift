// SPDX-License-Identifier: Apache-2.0
// outputFormat gives back the format it was set to.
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

func probe_Foundation_PropertyListEncoder_format_set_and_read_back_openstep(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .openStep
    r.record("format", name(e.outputFormat))
    r.record("rawValue", e.outputFormat.rawValue)
}
