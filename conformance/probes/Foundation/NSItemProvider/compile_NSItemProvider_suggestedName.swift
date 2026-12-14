// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_suggestedName(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<NSItemProvider, String?> = \NSItemProvider.suggestedName
    r.record("compiled", true)
}
