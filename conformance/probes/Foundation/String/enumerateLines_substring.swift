// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_substring(_ r: Recorder) {
    let slice = "skip\nab\ncd\nskip".dropFirst(5).dropLast(5)
    var lines: [String] = []
    slice.enumerateLines { line, _ in lines.append(line) }
    r.record("lines", lines)
}
