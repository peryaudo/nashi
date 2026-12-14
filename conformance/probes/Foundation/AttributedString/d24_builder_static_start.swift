// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d24_builder_static_start(_ r: Recorder) {
    let value = AttributeContainer.languageIdentifier("en").replacementIndex(1)
    r.record("language", value.languageIdentifier)
    r.record("index", value.replacementIndex)
}
