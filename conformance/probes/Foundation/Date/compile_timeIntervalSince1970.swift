// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_timeIntervalSince1970(_ r: Recorder) {
    let path: KeyPath<Date, TimeInterval> = \Date.timeIntervalSince1970
    r.record("writable", path is WritableKeyPath<Date, TimeInterval>)
}
