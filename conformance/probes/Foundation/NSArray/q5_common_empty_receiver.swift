// SPDX-License-Identifier: Apache-2.0
// Q5: firstObjectCommon(with:) of an empty receiver: whether nil.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_q5_common_empty_receiver(_ r: Recorder) {
    r.record("is_nil", NSArray().firstObjectCommon(with: ["a"]) == nil)
}
