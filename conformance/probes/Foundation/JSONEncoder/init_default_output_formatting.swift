// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the output formatting of a new encoder.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_init_default_output_formatting(_ r: Recorder) {
    let e = JSONEncoder()
    r.record("rawValue", e.outputFormatting.rawValue)
    r.record("isEmpty", e.outputFormatting.isEmpty)
}
