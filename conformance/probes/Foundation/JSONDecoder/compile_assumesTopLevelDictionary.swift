// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_assumesTopLevelDictionary(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, Bool> = \JSONDecoder.assumesTopLevelDictionary
    _ = path
    r.record("compiled", true)
}
