// SPDX-License-Identifier: Apache-2.0
// update(with:) returns the member that was there.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_update(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    var f: F = [.withoutEscapingSlashes]
    let old = f.update(with: .withoutEscapingSlashes)
    let fresh = f.update(with: .sortedKeys)
    r.record("oldReturned", old == .withoutEscapingSlashes)
    r.record("freshIsNil", fresh == nil)
    r.record("count", f.rawValue.nonzeroBitCount)
}
