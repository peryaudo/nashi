// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_formSymmetricDifference_2(_ r: Recorder) {
    var result: CharacterSet = .whitespaces
    result.formSymmetricDifference(.whitespacesAndNewlines)
    r.record("membership", " \n\t!".unicodeScalars.map { result.contains($0) })
}
