// SPDX-License-Identifier: Apache-2.0
// Q1: contains of an NSMutableString equal to a member.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSOrderedSet_q1_contains_equal_mutable_string(_ r: Recorder) { r.record("contains", oset(["a", "b", "c"]).contains(ms("b"))) }
