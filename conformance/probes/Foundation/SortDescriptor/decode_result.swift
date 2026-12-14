// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_decode_result(_ r: Recorder) {
    let values = [-1, 0, 1].map(String.init)
    r.record("decoded", values.map { (try? JSONDecoder().decode(ComparisonResult.self, from: Data($0.utf8)))?.rawValue })
}
