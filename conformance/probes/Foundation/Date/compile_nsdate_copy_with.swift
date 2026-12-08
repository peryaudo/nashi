// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_nsdate_copy_with(_ r: Recorder) {
    let method: (NSDate) -> (NSZone?) -> Any = NSDate.copy(with:)
    _ = method
    r.record("compiled", true)
}
