// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_limit_other(_ r: Recorder) {
    let values: [Double] = [2e12, 5e13, 3e15, 0x1p60, -2e12, -5e13, -3e15, -0x1p60]
    r.record("descriptions", values.map { Date(timeIntervalSinceReferenceDate: $0).description })
}
