// SPDX-License-Identifier: Apache-2.0
// Unspecified (N10): the name of Data.Deallocator as text.
import Foundation
import ProbeKit

func probe_Foundation_Data_type_name_deallocator(_ r: Recorder) {
    r.record("deallocator", String(reflecting: Data.Deallocator.self))
}
