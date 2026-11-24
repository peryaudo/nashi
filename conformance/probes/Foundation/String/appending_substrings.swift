// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_substrings(_ r: Recorder) {
    let head = "xxhead".dropFirst(2)
    let tail = "tailyy".dropLast(2)
    r.record("value", head.appending(tail))
}
