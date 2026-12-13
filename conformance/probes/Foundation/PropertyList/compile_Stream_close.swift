// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.close(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_close(_ r: Recorder) {
    let f: (Stream) -> () -> Void = Stream.close
    _ = f
    r.record("compiled", true)
}
