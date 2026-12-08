// SPDX-License-Identifier: Apache-2.0
// B9: an object made from empty Data without a base, bridged to URL. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b9_empty_data_no_base_as_url(_ r: Recorder) {
    let n = NSURL(dataRepresentation: Data(), relativeTo: nil)
    let u = n as URL
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
}
