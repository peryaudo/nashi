// SPDX-License-Identifier: Apache-2.0
// Interaction: init(_:) of RangeReplaceableCollection with a sequence that has no contiguous storage.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_init_from_sequence(_ r: Recorder) {
    let d = Data(UInt8(250)...UInt8(255))
    r.record("bytes", Array(d))
}
