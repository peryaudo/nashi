// SPDX-License-Identifier: Apache-2.0
// init() gives the empty set.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_empty(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F()
    r.record("rawValue", f.rawValue)
    r.record("equalsLiteral", f == [])
}
