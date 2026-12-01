// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_data_using(_ r: Recorder) {
    let f: (NSString) -> (UInt) -> Data? = NSString.data(using:)
    _ = f
    r.record("compiled", true)
}
