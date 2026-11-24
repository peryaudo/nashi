// SPDX-License-Identifier: Apache-2.0
// dropLast and reversed.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_drop_last_and_reversed(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    r.record("dropLast", Array(d.dropLast(2)))
    r.record("reversed", Array(d.reversed()))
}
