// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_components(_ r: Recorder) {
    var c = Locale.Language.Components(languageCode: "zh", script: "Hant", region: "TW")
    r.record("initial", [c.languageCode?.identifier ?? "nil", c.script?.identifier ?? "nil", c.region?.identifier ?? "nil"])
    r.record("language", Locale.Language(components: c).maximalIdentifier)
    c.script = nil
    r.record("noScript", Locale.Language(components: c).minimalIdentifier)
    let fromId = Locale.Language.Components(identifier: "en-Latn-US")
    r.record("fromIdentifier", [fromId.languageCode?.identifier ?? "nil", fromId.script?.identifier ?? "nil", fromId.region?.identifier ?? "nil"])
    let fromLang = Locale.Language.Components(language: Locale.Language(identifier: "es-419"))
    r.record("fromLanguage", [fromLang.languageCode?.identifier ?? "nil", fromLang.script?.identifier ?? "nil", fromLang.region?.identifier ?? "nil"])
    r.record("initForms", Locale.Language(languageCode: "sr", script: "Latn", region: "RS").maximalIdentifier)
}
