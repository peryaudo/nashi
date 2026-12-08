// SPDX-License-Identifier: Apache-2.0
// Q1: contains of a member of p, q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q1_contains_member_other(_ r: Recorder) { r.record("contains", oset(["p", "q", "r"]).contains("r")) }
