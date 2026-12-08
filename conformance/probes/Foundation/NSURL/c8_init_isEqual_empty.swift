// SPDX-License-Identifier: Apache-2.0
// C8: NSURL() isEqual to NSURL(string: ""). May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c8_init_isEqual_empty(_ r: Recorder) {
    let empty = NSURL(string: "")
    r.record("empty_isNil", empty == nil)
    let n = NSURL()
    r.record("isEqual", empty.map { n.isEqual($0) })
}
