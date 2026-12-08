// SPDX-License-Identifier: Apache-2.0
// Z6: an NSSet made from an array of three NSNull(): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z6_set_of_three_null(_ r: Recorder) {
    r.record("count", NSSet(array: [NSNull(), NSNull(), NSNull()]).count)
}
