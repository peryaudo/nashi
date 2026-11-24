// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_init_identifier(_ r: Recorder) {
    let make: (Calendar.Identifier) -> Calendar = Calendar.init(identifier:)
    _ = make
    r.record("compiled", true)
}
