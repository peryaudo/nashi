// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p12_range_description_empty(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 0, length: 0))
    r.record("description", v.description)
}
