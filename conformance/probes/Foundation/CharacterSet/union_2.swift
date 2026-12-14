// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_union_2(_ r: Recorder) {
    let left: CharacterSet = .whitespaces
    let result = left.union(.whitespacesAndNewlines)
    r.record("membership", " \n\t!".unicodeScalars.map { result.contains($0) })
}
