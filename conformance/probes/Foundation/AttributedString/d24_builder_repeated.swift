// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d24_builder_repeated(_ r: Recorder) {
    let value = AttributeContainer.languageIdentifier("en").languageIdentifier("fr")
    r.record("language", value.languageIdentifier)
    r.record("index", value.replacementIndex)
}
