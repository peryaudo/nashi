// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to: [:]) of an empty dictionary.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_q1_empty_with_empty(_ r: Recorder) {
    r.record("equal", NSDictionary().isEqual(to: [:]))
}
