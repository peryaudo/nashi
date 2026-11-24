// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_none(_ r: Recorder) {
    r.record("value", "alpha".commonPrefix(with: "beta"))
}
