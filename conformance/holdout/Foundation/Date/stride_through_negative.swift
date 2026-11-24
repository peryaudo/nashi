// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_stride_through_negative(_ r: Recorder) {
    let start = Date(timeIntervalSince1970: 100)
    let end = Date(timeIntervalSince1970: 0)
    r.record("through", stride(from: start, through: end, by: -50).map { $0.timeIntervalSince1970 })
    r.record("to", stride(from: start, to: end, by: -50).map { $0.timeIntervalSince1970 })
    r.record("wrongDirectionCount", stride(from: start, through: end, by: 50).map { $0.timeIntervalSince1970 }.count)
}
