// SPDX-License-Identifier: Apache-2.0
// The output format of a new encoder.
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

func probe_Foundation_PropertyListEncoder_init_default_output_format(_ r: Recorder) {
    let e = PropertyListEncoder()
    r.record("format", name(e.outputFormat))
    r.record("rawValue", e.outputFormat.rawValue)
}
