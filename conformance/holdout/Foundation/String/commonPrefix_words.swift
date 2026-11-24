// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_words(_ r: Recorder) {
    r.record("value", "conformance".commonPrefix(with: "conference"))
}
