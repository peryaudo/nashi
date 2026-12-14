// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_symmetricDifference_2(_ r: Recorder) {
    let left: CharacterSet = .whitespaces
    let result = left.symmetricDifference(.whitespacesAndNewlines)
    r.record("membership", " \n\t!".unicodeScalars.map { result.contains($0) })
}
