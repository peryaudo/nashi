// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_one_is_prefix(_ r: Recorder) {
    r.record("shorterReceiver", "ab".commonPrefix(with: "abc"))
    r.record("longerReceiver", "abc".commonPrefix(with: "ab"))
}
