// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the labels of the children of the custom mirror.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_children(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("labels", Mirror(reflecting: s).children.map { $0.label })
}
