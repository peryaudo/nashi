// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_file_option_raw_value(_ r: Recorder) {
    r.record("open_in_place", NSItemProviderFileOptions.openInPlace.rawValue)
}
