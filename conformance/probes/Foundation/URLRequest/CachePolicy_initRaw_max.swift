// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_initRaw_max(_ r: Recorder) {
    r.record("max_nil", NSURLRequest.CachePolicy(rawValue: UInt.max) == nil)
    r.record("hundred_nil", NSURLRequest.CachePolicy(rawValue: 100) == nil)
}
