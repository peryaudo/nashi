// SPDX-License-Identifier: Apache-2.0
// V4: p, w is a subset of p, q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v4_subset_not_other(_ r: Recorder) { r.record("subset", oset(["p", "w"]).isSubset(of: oset(["p", "q", "r"]))) }
