// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_unclosed_bracket(_ r: Recorder) {
    r.record("isNil", URLComponents(string: "http://[::1/x") == nil)
}
