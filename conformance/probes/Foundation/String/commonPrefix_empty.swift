// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_empty(_ r: Recorder) {
    r.record("emptyReceiver", "".commonPrefix(with: "abc"))
    r.record("emptyArgument", "abc".commonPrefix(with: ""))
}
