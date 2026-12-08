// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_conforms_nsdate_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSDate.self))
}
