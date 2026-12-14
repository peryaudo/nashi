// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_registeredTypeIdentifiers(_ r: Recorder) {
    let _: KeyPath<NSItemProvider, [String]> = \NSItemProvider.registeredTypeIdentifiers
    r.record("compiled", true)
}
