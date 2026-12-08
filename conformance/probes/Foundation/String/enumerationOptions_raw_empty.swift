// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerationOptions_raw_empty(_ r: Recorder) {
    let none: NSString.EnumerationOptions = []
    r.record("empty", none.rawValue)
}
