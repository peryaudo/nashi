// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) on an empty array: the result.
import Foundation
import ProbeKit

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w1_adding_empty(_ r: Recorder) {
    r.record("result", textsOf(NSArray().adding("a")))
}
