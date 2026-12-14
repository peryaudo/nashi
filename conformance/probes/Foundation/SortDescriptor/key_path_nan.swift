// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_key_path_nan(_ r: Recorder) {
    let values: [Double] = [3, .nan, 1, 2]
    let result = values.sorted(using: KeyPathComparator(\Double.self))
    r.record("values", result.map { $0.isNaN ? "nan" : String($0) })
}
