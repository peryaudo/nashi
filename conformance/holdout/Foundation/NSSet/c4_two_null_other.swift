// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with four NSNull(): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_two_null_other(_ r: Recorder) {
    r.record("count", NSSet(array: [NSNull(), NSNull(), NSNull(), NSNull()]).count)
}
