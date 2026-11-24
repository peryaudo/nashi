// SPDX-License-Identifier: Apache-2.0
// An array literal that names an option twice.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_literal_duplicates(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let a: F = [.sortedKeys, .sortedKeys]
    r.record("equalsSingle", a == .sortedKeys)
}
