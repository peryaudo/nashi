// SPDX-License-Identifier: Apache-2.0
// The language of the current locale every text probe is asked in.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_environment_language(_ r: Recorder) {
    r.record("language", Locale.current.language.languageCode?.identifier)
}
