// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_filter_array_bridged_types(_ r: Recorder) {
    let values: [Any] = ["one", 2, NSNumber(value: 3)]
    let result = (values as NSArray).filtered(using: NSPredicate(value: true))
    r.record("string", result.map { $0 is String })
    r.record("number", result.map { $0 is NSNumber })
    r.record("integer", result.map { $0 is Int })
}
