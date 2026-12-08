// SPDX-License-Identifier: Apache-2.0
// Q1: contains of an absent string in u, v, w, x.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q1_contains_absent_other(_ r: Recorder) { r.record("contains", oset(["u", "v", "w", "x"]).contains("z")) }
