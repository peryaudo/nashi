// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder:Equatable, in another form than the public probe compile_NSCoder_conforms_equatable.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_conforms_equatable_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("conforms", archiver as NSCoder == archiver as NSCoder)
}
