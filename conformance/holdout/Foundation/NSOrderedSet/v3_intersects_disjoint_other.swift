// SPDX-License-Identifier: Apache-2.0
// V3: intersects(_:) p, q with r, s.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersects_disjoint_other(_ r: Recorder) { r.record("intersects", oset(["p", "q"]).intersects(oset(["r", "s"]))) }
