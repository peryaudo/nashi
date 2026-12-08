// SPDX-License-Identifier: Apache-2.0
// R1: reversed of the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_r1_reversed_empty(_ r: Recorder) { r.record("count", NSOrderedSet().reversed.count) }
