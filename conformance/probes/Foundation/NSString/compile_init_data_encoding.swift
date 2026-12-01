// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_data_encoding(_ r: Recorder) {
    let f: (Data, UInt) -> NSString? = NSString.init(data:encoding:)
    _ = f
    r.record("compiled", true)
}
