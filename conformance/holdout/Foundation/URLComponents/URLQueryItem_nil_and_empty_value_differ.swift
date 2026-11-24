// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_nil_and_empty_value_differ(_ r: Recorder) {
    r.record("equal", URLQueryItem(name: "n", value: nil) == URLQueryItem(name: "n", value: ""))
}
