// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_different_component(_ r: Recorder) {
    r.record("equal", URLComponents(string: "http://example.com/a") == URLComponents(string: "http://example.com/b"))
}
