// SPDX-License-Identifier: Apache-2.0
// T2: description of the object NSURL(string:) gives for the empty string, if any.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t2_description_empty_object(_ r: Recorder) {
    let n = NSURL(string: "")
    r.record("isNil", n == nil)
    r.record("description", n?.description)
}
