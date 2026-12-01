// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_data_using_allowLossyConversion(_ r: Recorder) {
    let f: (NSString) -> (UInt, Bool) -> Data? = NSString.data(using:allowLossyConversion:)
    _ = f
    r.record("compiled", true)
}
