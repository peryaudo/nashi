// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_nil_and_empty_query(_ r: Recorder) {
    r.record("equal", URLComponents(string: "http://example.com/") == URLComponents(string: "http://example.com/?"))
}
