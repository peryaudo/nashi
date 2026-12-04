// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoding.encode(with:), in another form than the public probe compile_NSCoding_encode_with.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoding_encode_with_other(_ r: Recorder) {
    let f: (NSNumber) -> (NSCoder) -> Void = NSNumber.encode(with:)
    _ = f
    r.record("compiled", true)
}
