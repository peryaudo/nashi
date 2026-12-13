// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_quotes_separators_variant(_ r: Recorder) {
    r.record("quotes", "he said \"go\" it's 'fine'".capitalized)
    r.record("punct", "a,b;c.d-e_f/g".capitalized)
    r.record("spaces", "   x   yY   ".capitalized)
    r.record("digits", "3rd 4TH a1b".capitalized)
}
