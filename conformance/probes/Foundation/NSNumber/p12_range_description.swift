// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p12_range_description(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 4, length: 10))
    r.record("description", v.description)
}
