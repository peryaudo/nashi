// SPDX-License-Identifier: Apache-2.0
// The empty array literal is the empty set.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_empty_literal(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f: F = []
    r.record("rawValue", f.rawValue)
    r.record("isEmpty", f.isEmpty)
}
