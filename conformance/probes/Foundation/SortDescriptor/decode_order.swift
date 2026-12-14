// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_decode_order(_ r: Recorder) {
    let values = ["true", "false"]
    r.record("forward", values.map { (try? JSONDecoder().decode(SortOrder.self, from: Data($0.utf8))) == .forward })
}
