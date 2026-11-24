// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_chain(_ r: Recorder) {
    r.record("value", "a".appending("b").appending("c").appending(""))
}
