// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_empty_and_simple(_ r: Recorder) {
    r.record("empty", DateComponents().description)
    r.record("ymd", DateComponents(year: 2024, month: 3, day: 10).description)
    r.record("debug", DateComponents(year: 2024, month: 3, day: 10).debugDescription)
}
