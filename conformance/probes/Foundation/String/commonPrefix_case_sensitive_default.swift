// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_case_sensitive_default(_ r: Recorder) {
    r.record("value", "heLLo".commonPrefix(with: "help"))
}
