// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_code_equality(_ r: Recorder) {
    let known = URLError.Code(rawValue: -999)
    let unknown = URLError.Code(rawValue: 12345)
    r.record("rawValue", unknown.rawValue)
    r.record("knownEqualsCancelled", known == .cancelled)
    r.record("knownHashesAgree", known.hashValue == URLError.Code.cancelled.hashValue)
    r.record("unknownEqualsCancelled", unknown == .cancelled)
    r.record("unknownRoundTrips", URLError.Code(rawValue: unknown.rawValue) == unknown)
}
