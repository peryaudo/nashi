// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g7_range_descriptions(_ r: Recorder) {
    let all = [NSRange(location: 3, length: 4), NSRange(location: 0, length: 0), NSRange(location: NSNotFound, length: 0)]
    r.record("description", all.map { $0.description })
    r.record("debugDescription", all.map { $0.debugDescription })
    r.record("describing", all.map { String(describing: $0) })
    r.record("interpolation", all.map { "\($0)" })
}
