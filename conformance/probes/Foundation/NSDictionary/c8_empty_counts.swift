// SPDX-License-Identifier: Apache-2.0
// C8: the count of NSDictionary() and of NSMutableDictionary().
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_c8_empty_counts(_ r: Recorder) {
    r.record("immutable", NSDictionary().count)
    r.record("mutable", NSMutableDictionary().count)
}
