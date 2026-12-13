// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_Attribution_initRaw_max(_ r: Recorder) {
    r.record("max_nil", NSURLRequest.Attribution(rawValue: UInt.max) == nil)
}
