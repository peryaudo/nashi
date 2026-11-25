// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_zero(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: 0)
    r.record("isEmpty", options.isEmpty)
    r.record("equalsEmptyLiteral", options == [])
}
