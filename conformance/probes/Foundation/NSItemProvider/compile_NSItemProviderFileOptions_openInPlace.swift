// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderFileOptions_openInPlace(_ r: Recorder) {
    let _: NSItemProviderFileOptions = NSItemProviderFileOptions.openInPlace
    r.record("compiled", true)
}
