// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) on an empty receiver.
import Foundation
import ProbeKit

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w2_addingObjects_empty_receiver(_ r: Recorder) {
    r.record("result", textsOf(NSArray().addingObjects(from: ["c", "d"])))
}
