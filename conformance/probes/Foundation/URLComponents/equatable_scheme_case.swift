// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_scheme_case(_ r: Recorder) {
    r.record("equal", URLComponents(string: "HTTP://example.com/") == URLComponents(string: "http://example.com/"))
}
