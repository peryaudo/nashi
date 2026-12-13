// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.open(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_open(_ r: Recorder) {
    let f: (Stream) -> () -> Void = Stream.open
    _ = f
    r.record("compiled", true)
}
