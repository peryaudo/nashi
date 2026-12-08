// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_nstimezone_default(_ r: Recorder) {
    let read: () -> TimeZone = { NSTimeZone.default }
    let write: (TimeZone) -> Void = { NSTimeZone.default = $0 }
    _ = read
    _ = write
    r.record("compiled", true)
}
