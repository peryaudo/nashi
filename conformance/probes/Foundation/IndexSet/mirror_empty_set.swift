// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the labels of the children of the custom mirror of an
// empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_empty_set(_ r: Recorder) {
    r.record("labels", Mirror(reflecting: IndexSet()).children.map { $0.label })
}
