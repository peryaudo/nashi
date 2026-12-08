// SPDX-License-Identifier: Apache-2.0
// T4: init(timeInterval: 10, sinceDate: the date 5): the interval (memo K3).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_since_date_label(_ r: Recorder) {
    r.record("value", NSDate(timeInterval: 10, sinceDate: Date(timeIntervalSinceReferenceDate: 5)).timeIntervalSinceReferenceDate)
}
