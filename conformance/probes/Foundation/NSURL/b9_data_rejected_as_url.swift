// SPDX-License-Identifier: Apache-2.0
// B9: an object made from bytes that URL(dataRepresentation:) may reject, bridged to URL. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b9_data_rejected_as_url(_ r: Recorder) {
    let raw = Data([0x20])
    let n = NSURL(dataRepresentation: raw, relativeTo: nil)
    let u = n as URL
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
}
