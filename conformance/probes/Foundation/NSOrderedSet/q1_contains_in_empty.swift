// SPDX-License-Identifier: Apache-2.0
// Q1: contains in the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_q1_contains_in_empty(_ r: Recorder) { r.record("contains", NSOrderedSet().contains("a")) }
