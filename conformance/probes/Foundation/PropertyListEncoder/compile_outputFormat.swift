// SPDX-License-Identifier: Apache-2.0
// Compile probe: outputFormat can be read and written, and its type is the format of PropertyListSerialization under the decoder's name.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_compile_outputFormat(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<PropertyListEncoder, PropertyListDecoder.PropertyListFormat> = \.outputFormat
    let same: ReferenceWritableKeyPath<PropertyListEncoder, PropertyListSerialization.PropertyListFormat> = k
    _ = same
    r.record("compiles", true)
}
