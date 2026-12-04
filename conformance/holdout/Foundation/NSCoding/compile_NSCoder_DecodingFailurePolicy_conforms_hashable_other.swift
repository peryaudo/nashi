// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy:Hashable, in another form than the public probe compile_NSCoder_DecodingFailurePolicy_conforms_hashable.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_conforms_hashable_other(_ r: Recorder) {
    let set: Set<NSCoder.DecodingFailurePolicy> = [.raiseException]
    r.record("conforms", set.count == 1)
}
