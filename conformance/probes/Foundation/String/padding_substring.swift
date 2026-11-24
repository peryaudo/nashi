// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_substring(_ r: Recorder) {
    let slice = "..abc..".dropFirst(2).dropLast(2)
    let pad = "<*>".dropFirst(1).dropLast(1)
    r.record("value", slice.padding(toLength: 6, withPad: pad, startingAt: 0))
}
