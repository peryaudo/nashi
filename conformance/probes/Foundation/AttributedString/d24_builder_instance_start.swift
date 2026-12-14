// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d24_builder_instance_start(_ r: Recorder) {
    let value = AttributeContainer().replacementIndex(0).languageIdentifier("ja")
    r.record("language", value.languageIdentifier)
    r.record("index", value.replacementIndex)
}
