// SPDX-License-Identifier: Apache-2.0
// Q1: contains of the number 1 in a set of strings.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q1_contains_number_in_strings(_ r: Recorder) { r.record("contains", oset(["a", "b", "c"]).contains(NSNumber(value: 1))) }
