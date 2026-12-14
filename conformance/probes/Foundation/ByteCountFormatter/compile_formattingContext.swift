// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_formattingContext(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<ByteCountFormatter, Formatter.Context> = \ByteCountFormatter.formattingContext
    _ = path
    r.record("compiled", true)
}
