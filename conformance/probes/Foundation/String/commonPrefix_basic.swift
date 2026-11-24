// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_basic(_ r: Recorder) {
    r.record("value", "interstellar".commonPrefix(with: "internet"))
}
