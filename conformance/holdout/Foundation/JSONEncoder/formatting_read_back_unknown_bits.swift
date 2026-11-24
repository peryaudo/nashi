// SPDX-License-Identifier: Apache-2.0
// outputFormatting returns undocumented bits as assigned.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_formatting_read_back_unknown_bits(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = JSONEncoder.OutputFormatting(rawValue: 1 << 30)
    r.record("rawValue", e.outputFormatting.rawValue)
}
